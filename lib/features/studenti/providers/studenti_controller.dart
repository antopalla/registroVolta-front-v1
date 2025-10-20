import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/studente_api_service.dart';
import '../../../core/models/studente.dart';

// 1. Definizione degli Stati per la pagina principale
abstract class StudentiState {}

class StudentiInitial extends StudentiState {}

class StudentiLoading extends StudentiState {}

class StudentiLoaded extends StudentiState {
  final List<Studente> studenti;
  StudentiLoaded(this.studenti);
}

class StudentiError extends StudentiState {
  final String message;
  StudentiError(this.message);
}

// 2. Il Controller (StateNotifier) che gestisce la logica della pagina Studenti
class StudentiController extends StateNotifier<StudentiState> {
  final StudenteApiService _apiService;
  final Ref _ref; // Necessario per invalidare altri provider

  StudentiController(this._apiService, this._ref) : super(StudentiInitial()) {
    fetchStudenti();
  }

  Future<void> fetchStudenti() async {
    try {
      state = StudentiLoading();
      final studenti = await _apiService.getAll();
      state = StudentiLoaded(studenti);
    } catch (e) {
      state = StudentiError(
        'Impossibile caricare gli studenti: ${e.toString()}',
      );
    }
  }

  Future<UsernamePasswordResponseDTO?> addStudente(
    AggiungiStudenteRequestDTO studente,
  ) async {
    try {
      final credentials = await _apiService.aggiungi(studente);
      _ref.invalidate(
        studenteListProvider,
      ); // Invalida la cache della lista base
      _ref.invalidate(
        studentiByCorsoProvider,
      ); // Invalida la cache di tutte le liste per corso
      await fetchStudenti();
      return credentials;
    } catch (e) {
      print('Errore aggiunta studente: ${e.toString()}');
      return null;
    }
  }

  Future<void> modificaStudente(ModificaStudenteRequestDTO studente) async {
    try {
      await _apiService.modifica(studente);
      _ref.invalidate(studenteListProvider);
      _ref.invalidate(studentiByCorsoProvider);
      await fetchStudenti();
    } catch (e) {
      print('Errore modifica studente: ${e.toString()}');
    }
  }

  Future<void> eliminaStudente(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(studenteListProvider);
      _ref.invalidate(studentiByCorsoProvider);
      await fetchStudenti();
    } catch (e) {
      print('Errore eliminazione studente: ${e.toString()}');
    }
  }
}

// 3. Il Provider per il Controller
final studentiControllerProvider =
    StateNotifierProvider<StudentiController, StudentiState>((ref) {
      return StudentiController(ref.watch(studenteApiServiceProvider), ref);
    });

// 4. Provider per la lista base di tutti gli studenti (usato nei dropdown)
final studenteListProvider = FutureProvider<List<Studente>>((ref) {
  return ref.watch(studenteApiServiceProvider).getAll();
});

// 5. Provider per la lista di studenti filtrata per corso (usato nel registro)
final studentiByCorsoProvider = FutureProvider.family<List<Studente>, int>((
  ref,
  idCorso,
) {
  return ref.watch(studenteApiServiceProvider).getStudentiByCorso(idCorso);
});
