import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/docente.dart';
import '../models/studente.dart'; // Per UsernamePasswordResponseDTO
import 'api_client.dart';

class DocenteApiService {
  final Dio _dio;
  DocenteApiService(this._dio);

  Future<List<Docente>> getAll() async {
    final response = await _dio.get('/tutor/docente/getAll');
    return (response.data as List)
        .map((json) => Docente.fromJson(json))
        .toList();
  }

  Future<UsernamePasswordResponseDTO> aggiungi(
    AggiungiDocenteRequestDTO docente,
  ) async {
    final response = await _dio.post(
      '/admin/docente/aggiungi',
      data: docente.toJson(),
    );
    return UsernamePasswordResponseDTO.fromJson(response.data);
  }

  Future<void> modifica(ModificaDocenteRequestDTO docente) async {
    await _dio.post('/docente/docente/modifica', data: docente.toJson());
  }

  Future<void> elimina(int id) async {
    await _dio.put('/admin/docente/elimina/$id');
  }
}

final docenteApiServiceProvider = Provider(
  (ref) => DocenteApiService(ref.watch(apiClientProvider)),
);
