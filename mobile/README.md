# Coliseo Fitness Club · App móvil (Flutter nativo)

App del cliente y del administrador. Consume la API REST de Spring Boot (`../backend`).
Solo usa dos paquetes: `http` y `shared_preferences`.

## 1. Requisitos
- Flutter SDK 3.38 o superior (Dart 3.10+): https://docs.flutter.dev/get-started/install. Comprueba con `flutter doctor`.
- Android Studio con un emulador, o un teléfono con depuración USB.
- En Windows, activa el **Modo de desarrollador** (`start ms-settings:developers`); Flutter lo necesita para compilar con plugins.
- El backend corriendo en el puerto 8080:
  `cd ../backend` y `mvn spring-boot:run "-Dspring-boot.run.profiles=h2"`

## 2. Primera vez
Esta carpeta ya incluye los archivos de plataforma (`android/`, `ios/`, etc.) y el permiso de internet
en `android/app/src/main/AndroidManifest.xml`. Solo hay que bajar las dependencias:

```powershell
cd mobile
flutter pub get
flutter analyze
```

`tools/preparar_android.ps1` agrega el permiso de internet y HTTP sin cifrar al `AndroidManifest.xml`;
solo hace falta correrlo si se regenera la carpeta `android/`.

## 3. Ejecutar
```powershell
flutter run                      # emulador Android (la API se ve en http://10.0.2.2:8080/api)
flutter run --dart-define=API_URL=http://192.168.1.50:8080/api   # teléfono físico: IP de tu PC
flutter test
```
El teléfono y la PC deben estar en la misma red Wi-Fi.

## 4. Usuarios de prueba (datos semilla)
| Rol | Correo | Contraseña |
|---|---|---|
| Admin | admin@coliseo.com | admin123 |
| Cliente | carlos@coliseo.com | 123456 |

## 5. Pantallas
| Pantalla | Archivo |
|---|---|
| 01 Login | `lib/screens/login_screen.dart` |
| 02 Inicio (membresía, rutina de hoy, asistencia) | `lib/screens/inicio_screen.dart` |
| 03 Mi rutina | `lib/screens/rutina_screen.dart` |
| 04 Registro de entrenamiento | `lib/screens/registro_screen.dart` |
| 05 Mi progreso | `lib/screens/progreso_screen.dart` |
| 06 Perfil | `lib/screens/perfil_screen.dart` |
| 07 Panel admin | `lib/screens/admin/admin_screen.dart` |
| 08 Detalle de cliente | `lib/screens/admin/cliente_screen.dart` |
| Navegación del cliente | `lib/screens/cliente_shell.dart` |

## 6. Estructura
```
lib/
  main.dart            arranque y puerta de sesión
  config.dart          URL de la API
  theme/               colores y tema oscuro (negro/verde)
  models/              clases que reflejan los JSON de la API
  services/            api_client (HTTP + token) y sesion
  utils/               formato de fechas, dinero, etc.
  widgets/             componentes reutilizables
  screens/             pantallas
```
