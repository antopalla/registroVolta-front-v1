// lib/core/api/auth_api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Importa Riverpod
import 'api_client.dart'; // Importa il nostro nuovo client

// DTO per la richiesta, basato sulla tua specifica API

class LoginRequestDTO {
  final String username;

  final String password;

  LoginRequestDTO({required this.username, required this.password});

  Map<String, dynamic> toJson() => {'username': username, 'password': password};
}

// Modifica la classe per ricevere Dio come dipendenza
class AuthApiService {
  final Dio _dio;
  AuthApiService(this._dio); // Costruttore

  Future<String> login(LoginRequestDTO loginRequest) async {
    // La logica interna non cambia, ma ora usa l'istanza _dio passata
    try {
      final response = await _dio.post('/login', data: loginRequest.toJson());

      if (response.statusCode == 200) {
        final authHeader = response.headers['authorization'];
        if (authHeader != null && authHeader.isNotEmpty) {
          final token = authHeader.first;
          return token;
        } else {
          throw Exception('Header Authorization non trovato o malformato.');
        }
      } else {
        throw Exception('Errore durante il login.');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Credenziali non valide.');
      }
      throw Exception('Login fallito: ${e.message}');
    }
  }
}

// Modifica il provider per iniettare la dipendenza
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  // Otteniamo l'istanza di Dio dal nostro provider centralizzato
  final dio = ref.watch(apiClientProvider);
  // La passiamo al costruttore di AuthApiService
  return AuthApiService(dio);
});
