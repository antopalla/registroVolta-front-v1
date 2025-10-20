import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/studente.dart';
import 'api_client.dart';

class StudenteApiService {
  final Dio _dio;
  StudenteApiService(this._dio);

  Future<List<Studente>> getAll() async {
    final response = await _dio.get('/tutor/studente/getAll');
    return (response.data as List)
        .map((json) => Studente.fromJson(json))
        .toList();
  }

  // NUOVO METODO
  Future<UsernamePasswordResponseDTO> aggiungi(
    AggiungiStudenteRequestDTO studente,
  ) async {
    final response = await _dio.post(
      '/admin/studente/aggiungi',
      data: studente.toJson(),
    );
    // Eseguiamo il parsing della risposta e la restituiamo
    return UsernamePasswordResponseDTO.fromJson(response.data);
  }

  Future<List<Studente>> getStudentiByCorso(int idCorso) async {
    final response = await _dio.get(
      '/docente/studente/getStudentiByCorso/$idCorso',
    );
    return (response.data as List)
        .map((json) => Studente.fromJson(json))
        .toList();
  }

  Future<void> modifica(ModificaStudenteRequestDTO studente) async {
    await _dio.post('/studente/studente/modifica', data: studente.toJson());
  }

  Future<void> elimina(int studenteId) async {
    await _dio.put('/admin/studente/elimina/$studenteId');
  }
}

final studenteApiServiceProvider = Provider(
  (ref) => StudenteApiService(ref.watch(apiClientProvider)),
);
