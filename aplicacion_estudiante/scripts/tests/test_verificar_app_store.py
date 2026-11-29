"""Pruebas del filtro de metadatos; no sustituyen un archivo iOS firmado."""

import importlib.util
import plistlib
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "verificar_app_store.py"
SPEC = importlib.util.spec_from_file_location("verificar_app_store", SCRIPT)
VALIDADOR = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(VALIDADOR)


class ArchivoAppStoreTest(unittest.TestCase):
    def setUp(self):
        self.temporal = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporal.cleanup)
        self.app = Path(self.temporal.name) / "Runner.app"
        self.info = {
            "DTSDKName": "iphoneos26.0", "DTXcode": "2600",
            "MinimumOSVersion": "13.0", "CFBundleSupportedPlatforms": ["iPhoneOS"],
            "CFBundleIdentifier": VALIDADOR.bundle_id_fuente(),
        }
        self.escribir("Info.plist", self.info)
        self.privacidad = VALIDADOR.read_plist(VALIDADOR.ROOT / "ios/Runner/PrivacyInfo.xcprivacy")
        self.escribir("PrivacyInfo.xcprivacy", self.privacidad)
        self.escribir("Frameworks/Flutter.framework/PrivacyInfo.xcprivacy", {})
        for sdk in VALIDADOR.SDKS_CON_MANIFIESTO:
            self.escribir(f"Frameworks/{sdk}.framework/{sdk}_privacy.bundle/PrivacyInfo.xcprivacy", {})

    def escribir(self, ruta, contenido):
        destino = self.app / ruta
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(plistlib.dumps(contenido))

    def comprobar(self):
        errores = []
        VALIDADOR.check_archive(self.app, errores)
        return errores

    def test_acepta_metadatos_vigentes_y_manifiestos_incluidos(self):
        self.assertEqual(self.comprobar(), [])

    def test_rechaza_sdk_y_xcode_anteriores_al_minimo(self):
        self.info.update(DTSDKName="iphoneos18.5", DTXcode="1640")
        self.escribir("Info.plist", self.info)
        errores = " ".join(self.comprobar())
        self.assertIn("SDK iOS 26", errores)
        self.assertIn("Xcode 26", errores)

    def test_rechaza_simulador_y_destino_ios_anterior_a_13(self):
        self.info.update(DTSDKName="iphonesimulator26.0", MinimumOSVersion="12.0",
                         CFBundleSupportedPlatforms=["iPhoneSimulator"])
        self.escribir("Info.plist", self.info)
        errores = " ".join(self.comprobar())
        self.assertIn("simulador", errores)
        self.assertIn("iOS 13.0", errores)

    def test_rechaza_un_archivo_de_otra_aplicacion(self):
        self.info["CFBundleIdentifier"] = "pe.edu.upt.otra.aplicacion"
        self.escribir("Info.plist", self.info)
        self.assertIn("Bundle ID", " ".join(self.comprobar()))

    def test_rechaza_un_manifiesto_de_otra_variante(self):
        self.privacidad["NSPrivacyTracking"] = True
        self.escribir("PrivacyInfo.xcprivacy", self.privacidad)
        self.assertIn("manifiesto vigente", " ".join(self.comprobar()))

    def test_rechaza_la_omision_de_un_manifiesto_sdk(self):
        manifiesto = self.app / "Frameworks/geolocator_apple.framework/geolocator_apple_privacy.bundle/PrivacyInfo.xcprivacy"
        manifiesto.unlink()
        self.assertIn("geolocator_apple", " ".join(self.comprobar()))

    def test_rechaza_apis_sin_razones_de_uso(self):
        self.escribir("Frameworks/Flutter.framework/PrivacyInfo.xcprivacy", {
            "NSPrivacyAccessedAPITypes": [{
                "NSPrivacyAccessedAPIType": "NSPrivacyAccessedAPICategoryUserDefaults",
                "NSPrivacyAccessedAPITypeReasons": [],
            }],
        })
        self.assertIn("razones de uso", " ".join(self.comprobar()))


if __name__ == "__main__":
    unittest.main()
