import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'api_client.dart';

/// Estado de la sesión: quién inició sesión. La pantalla raíz escucha los cambios.
class Sesion extends ChangeNotifier {
  Sesion._();

  static final Sesion instancia = Sesion._();

  final ApiClient _api = ApiClient.instance;

  Usuario? usuario;

  /// Es true mientras se revisa si había una sesión guardada.
  bool iniciando = true;

  /// La pantalla raíz lo usa para cerrar las pantallas abiertas cuando expira la sesión.
  void Function()? alExpirar;

  Future<void> iniciar() async {
    _api.onNoAutorizado = () {
      usuario = null;
      alExpirar?.call();
      notifyListeners();
    };
    await _api.cargarToken();
    if (_api.haySesion) {
      try {
        usuario = Usuario.fromJson(await _api.getMapa('/me'));
      } catch (_) {
        await _api.guardarToken(null);
        usuario = null;
      }
    }
    iniciando = false;
    notifyListeners();
  }

  Future<void> entrar(String email, String password) async {
    final r = await _api.postMapa('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    final auth = AuthRespuesta.fromJson(r);
    await _api.guardarToken(auth.token);
    usuario = auth.usuario;
    notifyListeners();
  }

  Future<void> salir() async {
    await _api.guardarToken(null);
    usuario = null;
    notifyListeners();
  }

  void actualizarUsuario(Usuario u) {
    usuario = u;
    notifyListeners();
  }
}
