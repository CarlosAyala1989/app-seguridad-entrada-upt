# Portal de la variante solo intranet

Rama `aplicacion-sin-google` del repositorio `CarlosAyala1989/app-seguridad-entrada-upt`.
Sirve `/privacidad`, `/soporte`, `/eliminar-cuenta` y `/salud`, sin JavaScript de
navegador ni Google. La verificación de eliminación utiliza intranet y CAPTCHA;
solo después de autenticar al titular se presenta la confirmación de borrado.

## Dokploy

Crear otra Application, conservando la de main:

| Campo | Valor |
| --- | --- |
| Branch | aplicacion-sin-google |
| Build Path | /portal-privacidad-upt |
| Build Type | Dockerfile |
| Docker File | Dockerfile |
| Trigger Type | On Push |
| Watch Paths | portal-privacidad-upt/** |
| Puerto del dominio | 3000 |
| Dominio HTTPS | ingresoupt-estudiante.fottuto.men |

El Dockerfile ya incluye los dominios públicos de esta variante, `NODE_ENV` y
`PORT`. El portal puede arrancar sin variables adicionales en Dokploy. Para
cambiar los valores o personalizar los datos publicados, pegar en Environment:

```dotenv
NODE_ENV=production
PORT=3000
SITIO_PUBLICO_URL=https://ingresoupt-estudiante.fottuto.men
API_BASE_URL=https://api-sin-google.fottuto.men/api
RESPONSABLE_NOMBRE="Carlos Daniel Ayala Ramos"
SOPORTE_CORREO=ca2022074266@virtual.upt.pe
ALOJAMIENTO_DESCRIPCION="Infraestructura administrada por el responsable del servicio mediante Dokploy."
```

La API se despliega desde `CarlosAyala1989/proyecto-moviles-entrada-upt`, misma
rama, Build Path `/api-backend-entrada-upt`, puerto 3000, con la base y claves de
esta versión. El portal solo utiliza sus endpoints de eliminación; no recibe
credenciales SQL ni claves de QR/restricciones. Primero desplegar la API.

El Dockerfile usa Node 24, usuario node y healthcheck `/salud`. No requiere
volúmenes, una base propia, ni compilación de recursos web. Las llamadas a la
API son del servidor; no hace falta ampliar CORS. La API puede tardar al cargar
el CAPTCHA o consultar la intranet: el portal contempla esos tiempos.

## Protección y datos

Los formularios exigen el origen HTTPS exacto. `Referrer-Policy: same-origin`
conserva Origin al enviarlos y evita enviar Referer a otros sitios. Se rechazan
orígenes nulos o ausentes y solicitudes cross-site. La cookie temporal de borrado
es HttpOnly, Secure y SameSite=Lax. La verificación inicial caduca en 10 minutos; al confirmar se convierte en un comprobante de hasta 31 días, que caduca un día después de la fecha de borrado. La contraseña se usa
solo para la verificación: no se coloca en cookies, URLs, logs ni campos devueltos.

La CSP solo permite formularios al propio sitio; `data:` se limita a imágenes
para mostrar el CAPTCHA PNG. `Cache-Control: no-store, no-transform` evita que
Cloudflare oculte el correo con un script incompatible con la CSP.

La política 1.4 identifica al responsable y el plazo de 30 días. Esta variante
no consulta GPS ni aplica geocercas. La identidad, sesiones, autorizaciones y
vigencia/uso único del QR siguen comprobándose. Configurar los respaldos y logs
externos con el máximo de 30 días acordado.

## Comprobación

```bash
npm run check
npm test
docker build -t upt-portal-sin-google .
```

Después del deploy, abrir las tres páginas por HTTPS y completar el CAPTCHA y
eliminación con una cuenta de prueba de intranet. El proceso no modifica la
cuenta académica de la universidad. Las páginas informativas siguen disponibles
si cae la API; el formulario informa el fallo sin afirmar que hubo borrado.

## Borrado programado

Confirmar revoca de inmediato acceso, sesiones, dispositivos y QR. La cuenta
queda inactiva y se borra completamente de la base operativa a los 30 días.
El portal muestra la fecha en hora de Lima y distingue PROGRAMADA de COMPLETADA.
El acceso al comprobante no reinicia el plazo. No queda una referencia de bloqueo
después del borrado. Desplegar primero la API con migración 018 y comprobar
`eliminacion_cuenta_plazo_dias: 30` en `/api`; después publicar este portal.
