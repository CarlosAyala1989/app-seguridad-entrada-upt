import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { crearServidor } from '../src/server.js';
import { cargarConfiguracion } from '../src/config.js';

const config = cargarConfiguracion({ NODE_ENV: 'production', SITIO_PUBLICO_URL: 'https://portal.upt.test', API_BASE_URL: 'https://api.upt.test/api' });
let estado = 'LISTA';
let falloApi = false;
let credencial;
const llamadas = [];
const id = 'b35ea0f5-764f-4f20-8de1-09d0db9eb644';
const transaccion = '21714cc3-6d43-4242-84d1-a922960a0234';
const programadaPara = new Date(Date.now() + 30 * 86400000).toISOString();
const servidor = crearServidor({ config, solicitar: async (url, opciones) => {
  llamadas.push(url);
  assert.equal(opciones.redirect, 'error');
  const datos = JSON.parse(opciones.body);
  if (falloApi) return Response.json({ error: { mensaje: 'Fallo de prueba' } }, { status: 503 });
  if (url.endsWith('/intranet/captcha')) return Response.json({ datos: { transaccion_id: transaccion, imagen_base64: 'AQID', tipo_imagen: 'image/png' } });
  if (url.endsWith('/intranet/verificar')) {
    assert.match(datos.verificador, /^[A-Za-z0-9_-]{43}$/);
    assert.equal(datos.transaccion_id, transaccion);
    if (datos.contrasena !== '123456' || datos.captcha !== '12345') return Response.json({ error: { mensaje: 'Credenciales o CAPTCHA incorrectos.' } }, { status: 401 });
    credencial = { id, verificador: datos.verificador };
    estado = 'LISTA';
    return Response.json({ datos: { id, estado } });
  }
  assert.equal(datos.id, credencial.id);
  assert.equal(datos.verificador, credencial.verificador);
  if (url.endsWith('/confirmar')) { assert.equal(datos.confirmacion, 'ELIMINAR'); estado = 'PROGRAMADA'; }
  if (url.endsWith('/cancelar')) estado = 'PENDIENTE';
  return Response.json({ datos: { estado, ...(['PROGRAMADA', 'COMPLETADA'].includes(estado) ? { programada_para: programadaPara } : {}), ...(estado === 'LISTA' ? { cuenta: { nombre: '<script>alert(1)</script>', codigo: '2020000000', correo: null } } : {}) } });
} });
let base;
before(async () => {
  await new Promise((resolve) => servidor.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${servidor.address().port}`;
});
after(async () => { servidor.closeAllConnections(); await new Promise((resolve) => servidor.close(resolve)); });
const formulario = `transaccion_id=${transaccion}&codigo=2020000000&contrasena=123456&captcha=12345`;
const post = (ruta, cookie, cuerpo = '', origen = config.origen, cabeceras = {}) => fetch(`${base}${ruta}`, { method: 'POST', redirect: 'manual', headers: { ...(origen === null ? {} : { origin: origen }), 'content-type': 'application/x-www-form-urlencoded', ...(cookie ? { cookie } : {}), ...cabeceras }, body: cuerpo });

describe('Portal sin Google: intranet y confirmación de eliminación', () => {
  it('sirve las páginas y el CAPTCHA sin enlaces ni formularios Google', async () => {
    for (const ruta of ['/', '/privacidad', '/soporte', '/eliminar-cuenta']) {
      const res = await fetch(`${base}${ruta}`);
      assert.equal(res.status, 200);
      assert.equal(res.headers.get('cache-control'), 'no-store, no-transform');
      assert.equal(res.headers.get('referrer-policy'), 'same-origin');
      assert.ok(res.headers.get('content-security-policy').includes("form-action 'self';"));
      assert.ok(!res.headers.get('content-security-policy').includes('accounts.google.com'));
      const html = await res.text();
      assert.ok(html.includes('Carlos Daniel Ayala Ramos'));
      assert.ok(!html.includes('<script'));
      assert.ok(!html.includes('Google'));
      if (ruta === '/eliminar-cuenta') {
        assert.ok(html.includes('type="password"'));
        assert.ok(html.includes('data:image/png;base64,AQID'));
        assert.ok(html.includes('Verificar con intranet'));
      }
    }
    assert.equal((await fetch(`${base}/assets/styles.css`)).status, 200);
    assert.equal((await fetch(`${base}/assets/logo-upt.png`)).status, 200);
  });

  it('rechaza CSRF, orígenes nulos y rutas antiguas sin llamar a la API', async () => {
    const total = llamadas.length;
    for (const origen of ['https://ajeno.test', 'https://portal.upt.test.ajeno.test', 'null', null]) {
      assert.equal((await post('/acciones/eliminacion/verificar', null, formulario, origen)).status, 403);
    }
    assert.equal((await post('/acciones/eliminacion/verificar', null, formulario, config.origen, { 'sec-fetch-site': 'cross-site' })).status, 403);
    assert.equal((await fetch(`${base}/acciones/eliminacion/confirmar`)).status, 404);
    assert.equal((await post('/acciones/eliminacion/iniciar')).status, 404);
    assert.equal(llamadas.length, total);
  });

  it('programa a 30 días, conserva el comprobante y distingue el borrado completado', async () => {
    const res = await post('/acciones/eliminacion/verificar', null, formulario);
    assert.equal(res.status, 303);
    assert.equal(res.headers.get('location'), '/eliminar-cuenta');
    const setCookie = res.headers.get('set-cookie');
    for (const valor of ['__Host-upt-eliminacion=', 'HttpOnly', 'Secure', 'SameSite=Lax']) assert.ok(setCookie.includes(valor));
    const cookie = setCookie.split(';')[0];
    const lista = await fetch(`${base}/eliminar-cuenta`, { headers: { cookie } });
    const html = await lista.text();
    assert.ok(html.includes('&lt;script&gt;'));
    assert.ok(html.includes('2020000000'));
    assert.ok(!html.includes(credencial.verificador));
    assert.ok(!html.includes('123456'));
    assert.equal((await post('/acciones/eliminacion/confirmar', cookie, 'entiendo=si&confirmacion=eliminar')).status, 400);
    assert.equal(estado, 'LISTA');
    const confirmacion = await post('/acciones/eliminacion/confirmar', cookie, 'entiendo=si&confirmacion=ELIMINAR');
    assert.equal(confirmacion.status, 303);
    const maxAge = Number(confirmacion.headers.get('set-cookie').match(/Max-Age=(\d+)/)[1]);
    assert.ok(maxAge > 30 * 86400 && maxAge <= 31 * 86400);
    const fin = await fetch(`${base}/eliminar-cuenta`, { headers: { cookie } });
    const resultado = await fin.text();
    assert.ok(resultado.includes('Eliminación programada'));
    assert.ok(resultado.includes('hora de Lima'));
    assert.ok(!resultado.includes('Cuenta eliminada'));
    assert.ok(!resultado.includes('2020000000'));
    assert.ok(!resultado.includes('type="password"'));
    estado = 'COMPLETADA';
    const completada = await fetch(`${base}/eliminar-cuenta`, { headers: { cookie } });
    assert.ok((await completada.text()).includes('Cuenta eliminada'));
  });

  it('un fallo de intranet no guarda cookie ni devuelve la contraseña en el HTML', async () => {
    const res = await post('/acciones/eliminacion/verificar', null, formulario.replace('contrasena=123456', 'contrasena=654321'));
    assert.equal(res.status, 401);
    assert.equal(res.headers.get('set-cookie'), null);
    assert.ok(!(await res.text()).includes('654321'));
  });

  it('la caída de la API no impide leer privacidad ni se presenta como un borrado', async () => {
    falloApi = true;
    assert.equal((await fetch(`${base}/privacidad`)).status, 200);
    assert.equal((await fetch(`${base}/eliminar-cuenta`)).status, 200);
    const fallida = await post('/acciones/eliminacion/verificar', null, formulario);
    assert.equal(fallida.status, 503);
    assert.ok(!(await fallida.text()).includes('<h1>Cuenta eliminada'));
    falloApi = false;
  });

  it('configuración de producción exige URLs y HTTPS público', () => {
    assert.throws(() => cargarConfiguracion({ NODE_ENV: 'production' }), /SITIO_PUBLICO_URL/);
    assert.throws(() => cargarConfiguracion({ NODE_ENV: 'production', SITIO_PUBLICO_URL: 'http://portal.test', API_BASE_URL: 'https://api.test/api' }), /HTTPS/);
    assert.throws(() => cargarConfiguracion({ NODE_ENV: 'production', SITIO_PUBLICO_URL: 'https://portal.test', API_BASE_URL: 'http://api.test/api' }), /HTTPS/);
    assert.throws(() => cargarConfiguracion({ SOPORTE_CORREO: '<script>' }), /SOPORTE_CORREO/);
  });
});
