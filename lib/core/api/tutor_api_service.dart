import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/studente.dart'; // Riutilizziamo il DTO delle credenziali
import '../models/tutor.dart';
import 'api_client.dart';

class TutorApiService {
  final Dio _dio;
  TutorApiService(this._dio);

  /// Recupera tutti i tutor.
  /// NOTA: Endpoint ipotizzato basato sulla coerenza con le altre API.
  Future<List<Tutor>> getAll() async {
    final response = await _dio.get('/admin/tutor/getAll');
    return (response.data as List).map((json) => Tutor.fromJson(json)).toList();
  }

  /// Aggiunge un nuovo tutor e restituisce le sue credenziali.
  Future<UsernamePasswordResponseDTO> aggiungi(AggiungiTutorRequestDTO tutor) async {
    final response = await _dio.post('/admin/tutor/aggiungi', data: tutor.toJson());
    return UsernamePasswordResponseDTO.fromJson(response.data);
  }

  /// Modifica un tutor esistente.
  Future<void> modifica(ModificaTutorRequestDTO tutor) async {
    await _dio.post('/tutor/tutor/modifica', data: tutor.toJson());
  }

  /// Elimina un tutor.
  /// NOTA: Endpoint ipotizzato basato sulla coerenza con le altre API.
  Future<void> elimina(int id) async {
    await _dio.put('/admin/tutor/elimina/$id');
  }
}

final tutorApiServiceProvider = Provider((ref) => TutorApiService(ref.watch(apiClientProvider)));
