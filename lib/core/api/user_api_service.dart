import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/utente.dart';
import '../models/auth_dtos.dart'; 
import 'api_client.dart'; // Il nostro client Dio centralizzato

class UserApiService {
  final Dio _dio;
  UserApiService(this._dio);

  Future<Utente> getUtente() async {
    try {
      final response = await _dio.get('/authorized/utente/getUtente');
      return Utente.fromJson(response.data);
    } on DioException catch (e) {
      // Gestione errore
      throw Exception('Errore nel recupero dati utente: ${e.message}');
    }
  }

  Future<void> cambiaPassword(CambiaPasswordRequestDTO dto) async {
    try {
      await _dio.post('/authorized/utente/cambiaPassword', data: dto.toJson());
    } on DioException catch (e) {
      // Fornisce un messaggio di errore più utile dal backend
      final errorMessage = e.response?.data?['message'] ?? e.message;
      throw Exception('Errore cambio password: $errorMessage');
    }
  }
}

final userApiServiceProvider = Provider<UserApiService>((ref) {
  return UserApiService(ref.watch(apiClientProvider));
});