import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/corso_api_service.dart';
import '../../../core/models/corso.dart';

// 1. DEFINIZIONE DEGLI STATI
// Usiamo una classe astratta per rappresentare tutti i possibili stati della nostra UI.
// Questo approccio (sealed classes) è molto pulito e potente.

abstract class CorsiState {}

class CorsiInitial extends CorsiState {}

class CorsiLoading extends CorsiState {}

class CorsiLoaded extends CorsiState {
  final List<Corso> corsi;
  CorsiLoaded(this.corsi);
}

class CorsiError extends CorsiState {
  final String message;
  CorsiError(this.message);
}

// 2. IL CONTROLLER (STATE NOTIFIER)
// Questa classe contiene la logica per passare da uno stato all'altro.

class CorsiController extends StateNotifier<CorsiState> {
  final CorsoApiService _apiService;
  final Ref _ref;
  // Il controller viene inizializzato con lo stato 'Initial' e subito dopo
  // chiama il metodo per caricare i dati.
  CorsiController(this._apiService, this._ref) : super(CorsiInitial()) {
    fetchCorsi();
  }

  // Metodo per recuperare la lista dei corsi
  Future<void> fetchCorsi() async {
    try {
      state = CorsiLoading();
      final corsi = await _apiService.getAll();
      state = CorsiLoaded(corsi);
    } catch (e) {
      state = CorsiError('Impossibile caricare i corsi: ${e.toString()}');
    }
  }

  // Metodo per aggiungere un nuovo corso
  Future<void> addCorso(AggiungiCorsoRequestDTO corso) async {
    try {
      await _apiService.aggiungi(corso);
      _ref.invalidate(corsiListProvider);
      // Dopo aver aggiunto con successo, ricarichiamo la lista per mostrare il nuovo dato.
      await fetchCorsi();
    } catch (e) {
      // In un'app reale, qui mostreresti un messaggio di errore all'utente (es. una SnackBar)
      print('Errore durante l\'aggiunta del corso: ${e.toString()}');
    }
  }

  // Metodo per modificare un corso esistente
  Future<void> updateCorso(ModificaCorsoRequestDTO corso) async {
    try {
      await _apiService.modifica(corso);
      _ref.invalidate(corsiListProvider);
      // Ricarichiamo la lista per mostrare i dati aggiornati.
      await fetchCorsi();
    } catch (e) {
      print('Errore durante la modifica del corso: ${e.toString()}');
    }
  }

  // Metodo per eliminare un corso
  Future<void> deleteCorso(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(corsiListProvider);
      // Ricarichiamo la lista per riflettere l'eliminazione.
      await fetchCorsi();

      // Approccio alternativo (Aggiornamento Ottimistico):
      // Per una UI più reattiva, potresti rimuovere l'elemento dalla lista locale
      // senza attendere il refetch completo.
      /*
      if (state is CorsiLoaded) {
        final updatedList = (state as CorsiLoaded).corsi.where((c) => c.id != id).toList();
        state = CorsiLoaded(updatedList);
      }
      */
    } catch (e) {
      print('Errore durante l\'eliminazione del corso: ${e.toString()}');
    }
  }
}

// 3. IL PROVIDER
// Questo è ciò che la nostra UI userà per interagire con il CorsiController.
final corsiControllerProvider =
    StateNotifierProvider<CorsiController, CorsiState>((ref) {
      // Il provider legge il servizio API e lo passa al controller.
      return CorsiController(ref.watch(corsoApiServiceProvider), ref);
    });

// Provider che fornisce solo la lista dei corsi, utile per i dropdown
final corsiListProvider = FutureProvider<List<Corso>>((ref) {
  return ref.watch(corsoApiServiceProvider).getAll();
});
