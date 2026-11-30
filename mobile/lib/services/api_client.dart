import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// Error devuelto por la API (o de conexión) con un mensaje listo para mostrar.
class ApiException implements Exception {
  ApiException(this.mensaje, [this.codigo]);

  final String mensaje;
  final int? codigo;

  @override
  String toString() => mensaje;
}

/// Cliente HTTP de la API de Coliseo. Guarda el JWT y lo envía en cada petición.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const _claveToken = 'coliseo_token';
  static const _tiempoMaximo = Duration(seconds: 15);

  String? _token;

  /// Se llama cuando el servidor rechaza el token (sesión expirada).
  void Function()? onNoAutorizado;

  bool get haySesion => _token != null;

  Future<void> cargarToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_claveToken);
    } catch (_) {
      _token = null;
    }
  }

  Future<void> guardarToken(String? token) async {
    _token = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token == null) {
        await prefs.remove(_claveToken);
      } else {
        await prefs.setString(_claveToken, token);
      }
    } catch (_) {
      // Sin almacenamiento: el token solo queda en memoria.
    }
  }

  Future<dynamic> get(String ruta) => _enviar('GET', ruta);

  Future<dynamic> post(String ruta, [Object? cuerpo]) => _enviar('POST', ruta, cuerpo);

  Future<dynamic> put(String ruta, [Object? cuerpo]) => _enviar('PUT', ruta, cuerpo);

  Future<Map<String, dynamic>> getMapa(String ruta) async =>
      (await get(ruta)) as Map<String, dynamic>;

  Future<List<dynamic>> getLista(String ruta) async =>
      (await get(ruta)) as List<dynamic>;

  Future<Map<String, dynamic>> postMapa(String ruta, [Object? cuerpo]) async =>
      (await post(ruta, cuerpo)) as Map<String, dynamic>;

  Future<dynamic> _enviar(String metodo, String ruta, [Object? cuerpo]) async {
    final uri = Uri.parse('${Config.apiUrl}$ruta');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _token;
    if (token != null) headers['Authorization'] = 'Bearer $token';
    final texto = cuerpo == null ? null : jsonEncode(cuerpo);

    final http.Response res;
    try {
      final futuro = switch (metodo) {
        'POST' => http.post(uri, headers: headers, body: texto),
        'PUT' => http.put(uri, headers: headers, body: texto),
        _ => http.get(uri, headers: headers),
      };
      res = await futuro.timeout(_tiempoMaximo);
    } on TimeoutException {
      throw ApiException('El servidor tardó demasiado en responder.');
    } catch (_) {
      throw ApiException('No se pudo conectar con el servidor. ¿Está encendida la API?');
    }

    // Se decodifica como UTF-8 a mano: sin esto los acentos pueden salir mal.
    dynamic datos;
    if (res.bodyBytes.isNotEmpty) {
      try {
        datos = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        datos = null;
      }
    }

    if (res.statusCode == 401 && !ruta.startsWith('/auth/')) {
      await guardarToken(null);
      onNoAutorizado?.call();
      throw ApiException('Tu sesión expiró. Inicia sesión de nuevo.', 401);
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      var mensaje = 'Error ${res.statusCode}';
      if (datos is Map && datos['mensaje'] is String) {
        mensaje = datos['mensaje'] as String;
      }
      throw ApiException(mensaje, res.statusCode);
    }
    return datos;
  }
}
