import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/modulo.dart';
import 'api_client.dart';

class ModuloApiService {
  final Dio _dio;
  ModuloApiService(this._dio);

  /// Recupera tutti i moduli.
  Future<List<Modulo>> getAll() async {
    final response = await _dio.get('/docente/modulo/getAll');
    return (response.data as List)
        .map((json) => Modulo.fromJson(json))
        .toList();
  }

  /// Aggiunge un nuovo modulo.
  Future<void> aggiungi(AggiungiModuloRequestDTO modulo) async {
    await _dio.post('/admin/modulo/aggiungi', data: modulo.toJson());
  }

  /// Modifica un modulo esistente.
  Future<void> modifica(ModificaModuloRequestDTO modulo) async {
    await _dio.post('/admin/modulo/modifica', data: modulo.toJson());
  }

  /// Elimina un modulo.
  Future<void> elimina(int id) async {
    await _dio.put('/admin/modulo/elimina/$id');
  }

  /// NUOVO METODO: Recupera tutti i moduli di un corso specifico.
  Future<List<Modulo>> getAllByCorso(int idCorso) async {
    final response = await _dio.get('/docente/modulo/getAllByCorso/$idCorso');
    return (response.data as List)
        .map((json) => Modulo.fromJson(json))
        .toList();
  }

  /// NUOVO METODO: Recupera solo i moduli del docente autenticato.
  Future<List<Modulo>> getAllByDocente() async {
    final response = await _dio.get('/docente/modulo/getAllByDocente');
    return (response.data as List)
        .map((json) => Modulo.fromJson(json))
        .toList();
  }
}

final moduloApiServiceProvider = Provider(
  (ref) => ModuloApiService(ref.watch(apiClientProvider)),
);
