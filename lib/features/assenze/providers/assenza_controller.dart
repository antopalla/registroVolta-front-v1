import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/assenza_api_service.dart';
import '../../../core/models/assenza.dart';

// Stati (invariati)
abstract class AssenzaState {}

class AssenzaInitial extends AssenzaState {}

class AssenzaLoading extends AssenzaState {}

class AssenzaLoaded extends AssenzaState {
  final List<Assenza> assenze;
  AssenzaLoaded(this.assenze);
}

class AssenzaError extends AssenzaState {
  final String message;
  AssenzaError(this.message);
}

// Controller
class AssenzaController extends StateNotifier<AssenzaState> {
  final AssenzaApiService _apiService;
  final Ref _ref;

  AssenzaController(this._apiService, this._ref) : super(AssenzaInitial()) {
    fetchAssenze();
  }

  Future<void> fetchAssenze() async {
    try {
      state = AssenzaLoading();
      final assenze = await _apiService.getAll();
      state = AssenzaLoaded(assenze);
    } catch (e) {
      state = AssenzaError('Impossibile caricare le assenze: ${e.toString()}');
    }
  }

  Future<void> addAssenza(AggiungiAssenzaRequestDTO assenza) async {
    try {
      await _apiService.aggiungi(assenza);
      // --- CORREZIONE QUI ---
      // Invalida la cache della lezione specifica per un aggiornamento immediato
      _ref.invalidate(assenzeByLezioneProvider(assenza.idLezione));
      await fetchAssenze();
    } catch (e) {
      print('Errore aggiunta assenza: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> updateAssenza(ModificaAssenzaRequestDTO assenza) async {
    try {
      await _apiService.modifica(assenza);
      _ref.invalidate(assenzaListProvider);
      _ref.invalidate(assenzeByLezioneProvider); // Invalida tutta la famiglia
      await fetchAssenze();
    } catch (e) {
      print('Errore modifica assenza: ${e.toString()}');
    }
  }

  Future<void> updateAssenzaByLezione(
    ModificaAssenzaRequestDTO assenza,
    int idLezione,
  ) async {
    try {
      await _apiService.modifica(assenza);
      _ref.invalidate(assenzaListProvider);
      _ref.invalidate(
        assenzeByLezioneProvider(idLezione),
      ); // Invalida la lezione specifica
      await fetchAssenze();
    } catch (e) {
      print('Errore modifica assenza: ${e.toString()}');
    }
  }

  Future<void> deleteAssenza(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(assenzaListProvider);
      await fetchAssenze();
    } catch (e) {
      print('Errore eliminazione assenza: ${e.toString()}');
    }
  }

  Future<void> deleteAssenzaByLezione(int idAssenza, int idLezione) async {
    try {
      await _apiService.elimina(idAssenza);
      _ref.invalidate(assenzaListProvider);
      _ref.invalidate(
        assenzeByLezioneProvider(idLezione),
      ); // Invalida la lezione specifica
      await fetchAssenze();
    } catch (e) {
      print('Errore eliminazione assenza: ${e.toString()}');
      rethrow;
    }
  }
}

// Provider del Controller
final assenzaControllerProvider =
    StateNotifierProvider<AssenzaController, AssenzaState>((ref) {
      return AssenzaController(ref.watch(assenzaApiServiceProvider), ref);
    });

// Provider per la lista generale di assenze
final assenzaListProvider = FutureProvider<List<Assenza>>((ref) {
  return ref.watch(assenzaApiServiceProvider).getAll();
});

// Provider.family per le assenze di una lezione specifica
final assenzeByLezioneProvider = FutureProvider.family<List<Assenza>, int>((
  ref,
  idLezione,
) {
  return ref.watch(assenzaApiServiceProvider).getAssenzeByLezione(idLezione);
});
