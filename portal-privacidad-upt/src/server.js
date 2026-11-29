import { createServer } from 'node:http';
import { randomBytes } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { cargarConfiguracion } from './config.js';
import { inicio, privacidad, soporte, eliminacion, fallo, noEncontrada } from './paginas.js';

const publicos = new URL('../public/', import.meta.url);
const patronCookie = /^([a-f0-9-]{36})\.([A-Za-z0-9_-]{43})$/;

export function crearServidor({ config = cargarConfiguracion(), solicitar = fetch } = {}) {
  const nombreCookie = config.produccion ? '__Host-upt-eliminacion' : 'upt-eliminacion';
  const cookie = (valor, borrar = false, segundos = 600) => `${nombreCookie}=${valor}; Path=/; HttpOnly; SameSite=Lax; Max-Age=${borrar ? 0 : segundos}${config.produccion ? '; Secure' : ''}`;
  const cookieComprobante = (credencial, resultado) => {
    const fecha = Date.parse(resultado.programada_para);
    if (!Number.isFinite(fecha)) throw new Error('La fecha de eliminación no es válida.');
    const segundos = Math.min(31 * 86400, Math.max(600, Math.ceil((fecha - Date.now()) / 1000) + 86400));
    return cookie(`${credencial.id}.${credencial.verificador}`, false, segundos);
  };
  const leerCredencial = (req) => {
    const entrada = (req.headers.cookie || '').split(';').map((parte) => parte.trim()).find((parte) => parte.startsWith(`${nombreCookie}=`));
    const coincidencia = entrada?.slice(nombreCookie.length + 1).match(patronCookie);
    return coincidencia ? { id: coincidencia[1], verificador: coincidencia[2] } : null;
  };
  const api = async (operacion, datos, esperaMs = 12_000) => {
    const respuesta = await solicitar(`${config.api}/cuenta/eliminacion/${operacion}`, {
      method: 'POST', redirect: 'error', signal: AbortSignal.timeout(esperaMs),
      headers: { 'content-type': 'application/json', accept: 'application/json' }, body: JSON.stringify(datos),
    });
    const contenido = await respuesta.json();
    if (!respuesta.ok) {
      const error = new Error(contenido.error?.mensaje || 'El servicio no está disponible temporalmente.');
      error.estado = respuesta.status;
      throw error;
    }
    if (!contenido.datos) throw new Error('Respuesta del servicio no válida.');
    return contenido.datos;
  };
  const enviar = (res, pagina) => {
    res.writeHead(pagina.estado, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(pagina.html);
  };
  const redirigir = (res, destino, nuevaCookie) => {
    if (nuevaCookie) res.setHeader('Set-Cookie', nuevaCookie);
    res.writeHead(303, { Location: destino });
    res.end();
  };

  const servidor = createServer(async (req, res) => {
    res.setHeader('Content-Security-Policy', "default-src 'none'; style-src 'self'; img-src 'self' data:; form-action 'self'; base-uri 'none'; frame-ancestors 'none'");
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('X-Frame-Options', 'DENY');
    // Conserva Origin en formularios propios sin enviar Referer a otros sitios.
    // no-referrer provoca Origin: null en los POST de formularios HTML.
    res.setHeader('Referrer-Policy', 'same-origin');
    // Evita que Cloudflare oculte el correo con un script bloqueado por la CSP.
    res.setHeader('Cache-Control', 'no-store, no-transform');
    res.setHeader('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
    if (config.produccion) res.setHeader('Strict-Transport-Security', 'max-age=31536000');
    try {
      const ruta = new URL(req.url, config.origen).pathname;
      if (req.method === 'GET' && ruta === '/salud') {
        res.writeHead(200, { 'Content-Type': 'application/json' });
        return res.end(JSON.stringify({ estado: 'correcto' }));
      }
      if (req.method === 'GET' && ['/assets/styles.css', '/assets/logo-upt.png'].includes(ruta)) {
        const archivo = await readFile(new URL(ruta.slice('/assets/'.length), publicos));
        res.writeHead(200, { 'Content-Type': ruta.endsWith('.css') ? 'text/css; charset=utf-8' : 'image/png', 'Cache-Control': 'public, max-age=86400' });
        return res.end(archivo);
      }
      if (req.method === 'GET' && ruta === '/') return enviar(res, inicio(config));
      if (req.method === 'GET' && ruta === '/privacidad') return enviar(res, privacidad(config));
      if (req.method === 'GET' && ruta === '/soporte') return enviar(res, soporte(config));
      if (req.method === 'GET' && ruta === '/eliminar-cuenta') {
        const credencial = leerCredencial(req);
        let estado;
        let mensaje;
        if (credencial) {
          try {
            estado = await api('estado', credencial);
            if (estado.estado === 'PROGRAMADA') res.setHeader('Set-Cookie', cookieComprobante(credencial, estado));
          } catch (error) {
            if (error.estado === 410) res.setHeader('Set-Cookie', cookie('', true));
            mensaje = error.estado && error.estado < 500 ? error.message : 'No pudimos consultar el servicio. Vuelve a cargar esta página antes de iniciar otro proceso.';
          }
        }
        let captcha;
        if (!estado || !['LISTA', 'PROGRAMADA', 'COMPLETADA'].includes(estado.estado)) {
          try { captcha = await api('intranet/captcha', {}, 45_000); }
          catch { mensaje = 'No pudimos cargar el CAPTCHA de la intranet. Vuelve a consultar para reintentar.'; }
        }
        return enviar(res, eliminacion(config, estado, mensaje, captcha));
      }
      if (req.method !== 'POST' || !['/acciones/eliminacion/verificar', '/acciones/eliminacion/confirmar', '/acciones/eliminacion/cancelar'].includes(ruta)) return enviar(res, noEncontrada(config));
      if (req.headers.origin !== config.origen || req.headers['sec-fetch-site'] === 'cross-site') {
        return enviar(res, fallo(config, 'Abre el proceso desde este sitio para continuar de forma segura.', 403));
      }
      if (!req.headers['content-type']?.startsWith('application/x-www-form-urlencoded')) return enviar(res, fallo(config, 'El formato del formulario no es válido.', 415));
      let cuerpo = '';
      for await (const parte of req) {
        cuerpo += parte.toString('utf8');
        if (Buffer.byteLength(cuerpo) > 8192) return enviar(res, fallo(config, 'El formulario supera el tamaño permitido.', 413));
      }
      const datos = new URLSearchParams(cuerpo);
      if (ruta.endsWith('/verificar')) {
        const verificador = randomBytes(32).toString('base64url');
        const resultado = await api('intranet/verificar', {
          verificador, transaccion_id: datos.get('transaccion_id'), codigo: datos.get('codigo'),
          contrasena: datos.get('contrasena'), captcha: datos.get('captcha'),
        }, 120_000);
        if (!/^[a-f0-9-]{36}$/.test(resultado.id) || resultado.estado !== 'LISTA') throw new Error('Respuesta de verificación no válida.');
        return redirigir(res, '/eliminar-cuenta', cookie(`${resultado.id}.${verificador}`));
      }
      const credencial = leerCredencial(req);
      if (ruta.endsWith('/cancelar')) {
        if (credencial) await api('cancelar', credencial).catch(() => {});
        return redirigir(res, '/eliminar-cuenta', cookie('', true));
      }
      if (!credencial) return enviar(res, fallo(config, 'La verificación venció. Inicia de nuevo para confirmar tu cuenta.', 410));
      if (datos.get('confirmacion') !== 'ELIMINAR' || datos.get('entiendo') !== 'si') return enviar(res, fallo(config, 'Marca la confirmación y escribe ELIMINAR exactamente.', 400));
      const resultado = await api('confirmar', { ...credencial, confirmacion: 'ELIMINAR' });
      return redirigir(res, '/eliminar-cuenta', resultado.estado === 'PROGRAMADA' ? cookieComprobante(credencial, resultado) : undefined);
    } catch (error) {
      // No registrar URL, cookies, cuerpo, correo ni respuestas del proveedor.
      if (error.estado && error.estado < 500) return enviar(res, fallo(config, error.message, error.estado));
      return enviar(res, fallo(config, 'El servicio no está disponible temporalmente. Vuelve a intentarlo.'));
    }
  });
  servidor.requestTimeout = 20_000;
  servidor.headersTimeout = 15_000;
  return servidor;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const config = cargarConfiguracion();
  const servidor = crearServidor({ config });
  servidor.listen(config.puerto, '0.0.0.0', () => console.log(`Portal disponible en el puerto ${config.puerto}`));
  const cerrar = () => { servidor.close(() => process.exit(0)); setTimeout(() => process.exit(1), 10_000).unref(); };
  process.on('SIGTERM', cerrar);
  process.on('SIGINT', cerrar);
}
