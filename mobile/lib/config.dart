/// Configuración de la app.
class Config {
  /// URL base de la API.
  ///
  /// - Emulador de Android: 10.0.2.2 apunta al localhost de tu PC (valor por defecto).
  /// - Celular físico (misma red Wi-Fi que tu PC):
  ///   flutter run --dart-define=API_URL=http://IP_DE_TU_PC:8080/api
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8080/api',
  );
}
