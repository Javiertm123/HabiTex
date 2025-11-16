import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:habitechs/data/services/api_service.dart'; // Importa el Mesero
import 'package:habitechs/data/storage/secure_storage_service.dart'; // Importa la Bóveda

// --- 1. El Estado de Autenticación ---
// Define los posibles estados de la app
enum AuthStatus {
  unknown, // No sabemos si está logueado
  authenticated, // Está logueado
  unauthenticated, // No está logueado
}

// --- 2. El "Cerebro" (Notifier) ---
// Esta clase maneja el estado de autenticación
class AuthNotifier extends StateNotifier<AuthStatus> {
  final Dio _dio;
  final SecureStorageService _storage;

  AuthNotifier(this._dio, this._storage) : super(AuthStatus.unknown) {
    _checkAuthStatus(); // Comprobar el estado al iniciar la app
  }

  // Al iniciar, revisa la bóveda
  Future<void> _checkAuthStatus() async {
    final token = await _storage.readToken();
    if (token != null) {
      state = AuthStatus.authenticated;
    } else {
      state = AuthStatus.unauthenticated;
    }
  }

  // --- Lógica de LOGIN (Acto 3: Carga, Try/Catch, Éxito, Error) ---
  Future<String?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/auth/login', // Llama al endpoint de Dev 1
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        // --- ÉXITO ---
        final token = response.data['token'] as String;
        final roles = (response.data['roles'] as List).cast<String>();

        await _storage.saveToken(token); // Guarda el token
        await _storage.saveRoles(roles); // Guarda el rol

        state = AuthStatus.authenticated; // Actualiza el estado
        return null; // Sin error
      }
    } on DioException catch (e) {
      // --- ERROR ---
      // Devuelve el mensaje de error de la API de Dev 1
      if (e.response?.statusCode == 401) {
        return "Email o contraseña inválidos";
      }
      return "Error de red. Intenta de nuevo.";
    }
    return "Error desconocido.";
  }

  // --- Lógica de LOGOUT ---
  Future<void> logout() async {
    await _storage.deleteToken(); // Borra el token de la bóveda
    state = AuthStatus.unauthenticated; // Actualiza el estado
  }
}

// --- 3. El Proveedor Global ---
// Este provider nos da acceso al "Cerebro" (AuthNotifier)
final authProvider = StateNotifierProvider<AuthNotifier, AuthStatus>((ref) {
  final dio = ref.watch(dioProvider);
  final storage = ref.watch(secureStorageProvider);
  return AuthNotifier(dio, storage);
});
