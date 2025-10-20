import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/assenza.dart';
import 'api_client.dart';

class AssenzaApiService {
  final Dio _dio;
  AssenzaApiService(this._dio);

  Future<List<Assenza>> getAll() async {
    final response = await _dio.get('/tutor/assenza/getAll');
    return (response.data as List).map((json) => Assenza.fromJson(json)).toList();
  }

    /// NUOVO METODO: Recupera tutte le assenze per una lezione specifica.
  Future<List<Assenza>> getAssenzeByLezione(int idLezione) async {
    final response = await _dio.get('/tutor/assenza/getAssenzeByLezione/$idLezione');
    return (response.data as List).map((json) => Assenza.fromJson(json)).toList();
  }

  Future<void> aggiungi(AggiungiAssenzaRequestDTO assenza) async {
    await _dio.post('/tutor/assenza/aggiungi', data: assenza.toJson());
  }

  Future<void> modifica(ModificaAssenzaRequestDTO assenza) async {
    await _dio.post('/tutor/assenza/modifica', data: assenza.toJson());
  }

  Future<void> elimina(int id) async {
    await _dio.put('/tutor/assenza/elimina/$id');
  }
}

final assenzaApiServiceProvider = Provider((ref) => AssenzaApiService(ref.watch(apiClientProvider)));
