# Rama aplicacion-sin-google

Acceso solo con intranet UPT y CAPTCHA, QR global sin GPS. API: `https://api-sin-google.fottuto.men/api`.
La API y el portal tienen Dockerfile y despliegue propio en esta rama. Ver la guía de publicación.

# Identidad UPT — aplicación de estudiante

Aplicación Flutter de identidad digital, QR de ingreso, historial y avisos.
Este directorio contiene exclusivamente la aplicación de estudiante.

```bash
flutter pub get
flutter analyze
flutter test
```

En Linux se ejecuta la aplicación real, también en modo debug:

```bash
flutter run -d linux
```

Usa la API `https://api-sin-google.fottuto.men/api`, restaura la sesión guardada
o muestra la bienvenida y permite acceder con la intranet. El QR sin conexión
requiere una cuenta y un dispositivo vinculados por la API; no se abre la
demostración con credenciales ficticias al iniciar Linux.

La configuración y los pendientes de publicación iOS se encuentran en
[docs/app_store/PUBLICACION.md](docs/app_store/PUBLICACION.md).
Las URL de privacidad, soporte y eliminación de `https://ingresoupt-estudiante.fottuto.men`
ya están incorporadas en la app y en
[config/app_store.json](config/app_store.json). Este archivo contiene solo
direcciones públicas y se incluye en Git; no añadir secretos ni credenciales.
Antes del envío a revisión hay que completar la configuración de eliminación
en la API desplegada y verificar el proceso real.

```bash
python3 scripts/verificar_app_store.py
# En un Mac, después de completar los pendientes externos y la firma:
bash scripts/compilar_app_store.sh config/app_store.json
```
