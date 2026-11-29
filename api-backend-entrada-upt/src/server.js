import { app } from './app.js';
import { grupoConexiones, verificarConexionBaseDatos } from './config/database.js';
import { entorno } from './config/env.js';
import { describirErrorBaseDatos } from './config/diagnostico_bd.js';
import { ejecutarMigraciones } from './base_datos/migraciones.js';
import { asegurarAdministradorInicial } from './base_datos/administrador_inicial.js';
import { iniciarDepuracionPrivacidad } from './modulos/cuenta/retencion.js';
import { asegurarAccesoGlobal } from './base_datos/variante_sin_google.js';
import { ejecutarEliminacionesProgramadas } from './modulos/cuenta/eliminacion_programada.js';

let servidor;
let detenerDepuracion;
try {
  // La API comienza a escuchar solo tras completar la preparación y comprobación de la base de datos.
  await ejecutarMigraciones({ grupoConexiones });
  await ejecutarEliminacionesProgramadas();
  await asegurarAccesoGlobal(grupoConexiones);
  await asegurarAdministradorInicial(grupoConexiones);
  await verificarConexionBaseDatos();
  detenerDepuracion = iniciarDepuracionPrivacidad();
  console.log('Conexión con la base de datos establecida');
  servidor = app.listen(entorno.port, '0.0.0.0', () => {
    console.log(`API disponible en http://localhost:${entorno.port}/api`);
  });
} catch (error) {
  console.error('La API no inició; falló la preparación de la base de datos:', error.message);
  console.error(describirErrorBaseDatos(error));
  await grupoConexiones.end();
  process.exitCode = 1;
}

async function cerrarServidor(senal) {
  detenerDepuracion?.();
  console.log(`\n${senal} recibido. Cerrando la API...`);

  // Se deja de aceptar nuevas conexiones HTTP antes de cerrar el grupo de conexiones de la base de datos.
  servidor.close(async () => {
    await grupoConexiones.end();
    process.exit(0);
  });

  // Límite de espera para evitar que el proceso permanezca abierto indefinidamente durante el cierre.
  setTimeout(() => process.exit(1), 10_000).unref();
}

if (servidor) {
  process.on('SIGINT', () => cerrarServidor('SIGINT'));
  process.on('SIGTERM', () => cerrarServidor('SIGTERM'));
}
