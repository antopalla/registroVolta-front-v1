import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sede.dart';
import 'api_client.dart';

class SedeApiService {
  final Dio _dio;
  SedeApiService(this._dio);

  /// Recupera tutte le sedi.
  /// NOTA: Endpoint ipotizzato.
  Future<List<Sede>> getAll() async {
    final response = await _dio.get('/docente/sede/getAll');
    return (response.data as List).map((json) => Sede.fromJson(json)).toList();
  }

  /// Aggiunge una nuova sede.
  Future<void> aggiungi(AggiungiSedeRequestDTO sede) async {
    await _dio.post('/admin/sede/aggiungi', data: sede.toJson());
  }

  /// Modifica una sede esistente.
  Future<void> modifica(ModificaSedeRequestDTO sede) async {
    await _dio.post('/admin/sede/modifica', data: sede.toJson());
  }

  /// Elimina una sede.
  Future<void> elimina(int id) async {
    await _dio.put('/admin/sede/elimina/$id');
  }
}

final sedeApiServiceProvider = Provider(
  (ref) => SedeApiService(ref.watch(apiClientProvider)),
);
