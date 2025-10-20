import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/corso.dart';
import 'api_client.dart';

class CorsoApiService {
  final Dio _dio;
  CorsoApiService(this._dio);

  Future<List<Corso>> getAll() async {
    final response = await _dio.get('/docente/corso/getAll');
    return (response.data as List).map((json) => Corso.fromJson(json)).toList();
  }

  Future<void> aggiungi(AggiungiCorsoRequestDTO corso) async {
    await _dio.post('/admin/corso/aggiungi', data: corso.toJson());
  }
  
  Future<void> modifica(ModificaCorsoRequestDTO corso) async {
    await _dio.post('/admin/corso/modifica', data: corso.toJson());
  }

  Future<void> elimina(int id) async {
    await _dio.put('/admin/corso/elimina/$id');
  }
}

final corsoApiServiceProvider = Provider((ref) => CorsoApiService(ref.watch(apiClientProvider)));