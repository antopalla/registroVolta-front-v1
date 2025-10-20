import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/lezione.dart';
import 'api_client.dart';

class LezioneApiService {
  final Dio _dio;
  LezioneApiService(this._dio);

  Future<List<Lezione>> getAll() async {
    final response = await _dio.get('/tutor/lezione/getAll');
    return (response.data as List).map((json) => Lezione.fromJson(json)).toList();
  }

  Future<void> aggiungi(AggiungiLezioneRequestDTO lezione) async {
    await _dio.post('/docente/lezione/aggiungi', data: lezione.toJson());
  }

  Future<void> modifica(ModificaLezioneRequestDTO lezione) async {
    await _dio.post('/docente/lezione/modifica', data: lezione.toJson());
  }

  Future<void> elimina(int id) async {
    await _dio.put('/docente/lezione/elimina/$id');
  }

  Future<List<Lezione>> getByCorsoAndData(int idCorso, DateTime data) async {
    // Formatta la data nel formato YYYY-MM-DD richiesto dall'API
    final String dataString = DateFormat('yyyy-MM-dd').format(data);
    final response = await _dio.get('/docente/lezione/getLezioniByCorsoIdAndData/$idCorso/$dataString');
    return (response.data as List).map((json) => Lezione.fromJson(json)).toList();
  }
}

final lezioneApiServiceProvider = Provider((ref) => LezioneApiService(ref.watch(apiClientProvider)));
