import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/docente_api_service.dart';
import '../../../core/models/docente.dart';
import '../../../core/models/studente.dart';

// Stati
abstract class DocenteState {}

class DocenteInitial extends DocenteState {}

class DocenteLoading extends DocenteState {}

class DocenteLoaded extends DocenteState {
  final List<Docente> docenti;
  DocenteLoaded(this.docenti);
}

class DocenteError extends DocenteState {
  final String message;
  DocenteError(this.message);
}

// Controller
class DocenteController extends StateNotifier<DocenteState> {
  final DocenteApiService _apiService;
  final Ref _ref;

  DocenteController(this._apiService, this._ref) : super(DocenteInitial()) {
    fetchDocenti();
  }

  Future<void> fetchDocenti() async {
    try {
      state = DocenteLoading();
      final docenti = await _apiService.getAll();
      state = DocenteLoaded(docenti);
    } catch (e) {
      state = DocenteError('Impossibile caricare i docenti: ${e.toString()}');
    }
  }

  Future<UsernamePasswordResponseDTO?> addDocente(
    AggiungiDocenteRequestDTO docente,
  ) async {
    try {
      final credentials = await _apiService.aggiungi(docente);
      _ref.invalidate(docenteListProvider);
      await fetchDocenti();
      return credentials;
    } catch (e) {
      print('Errore aggiunta docente: ${e.toString()}');
      return null;
    }
  }

  Future<void> updateDocente(ModificaDocenteRequestDTO docente) async {
    try {
      await _apiService.modifica(docente);
      _ref.invalidate(docenteListProvider);
      await fetchDocenti();
    } catch (e) {
      print('Errore modifica docente: ${e.toString()}');
    }
  }

  Future<void> deleteDocente(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(docenteListProvider);
      await fetchDocenti();
    } catch (e) {
      print('Errore eliminazione docente: ${e.toString()}');
    }
  }
}

// Provider del Controller
final docenteControllerProvider =
    StateNotifierProvider<DocenteController, DocenteState>((ref) {
      return DocenteController(ref.watch(docenteApiServiceProvider), ref);
    });

// Provider per la lista semplice, utile per i dropdown
final docenteListProvider = FutureProvider<List<Docente>>((ref) {
  return ref.watch(docenteApiServiceProvider).getAll();
});
