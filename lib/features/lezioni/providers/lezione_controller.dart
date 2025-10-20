import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/lezione_api_service.dart';
import '../../../core/models/lezione.dart';

// Stati (LezioneInitial, LezioneLoading, etc.)
abstract class LezioneState {}

class LezioneInitial extends LezioneState {}

class LezioneLoading extends LezioneState {}

class LezioneLoaded extends LezioneState {
  final List<Lezione> lezioni;
  LezioneLoaded(this.lezioni);
}

class LezioneError extends LezioneState {
  final String message;
  LezioneError(this.message);
}

// Controller
class LezioneController extends StateNotifier<LezioneState> {
  final LezioneApiService _apiService;

  final Ref _ref;

  LezioneController(this._apiService, this._ref) : super(LezioneInitial()) {
    fetchLezioni();
  }

  Future<void> fetchLezioni() async {
    try {
      state = LezioneLoading();
      final lezioni = await _apiService.getAll();
      state = LezioneLoaded(lezioni);
    } catch (e) {
      state = LezioneError('Impossibile caricare le lezioni: ${e.toString()}');
    }
  }

  Future<void> addLezione(AggiungiLezioneRequestDTO lezione) async {
    try {
      await _apiService.aggiungi(lezione);
      _ref.invalidate(lezioneListProvider);
      await fetchLezioni();
    } catch (e) {
      print('Errore aggiunta lezione: ${e.toString()}');
    }
  }

  Future<void> updateLezione(ModificaLezioneRequestDTO lezione) async {
    try {
      await _apiService.modifica(lezione);
      _ref.invalidate(lezioneListProvider);
      await fetchLezioni();
    } catch (e) {
      print('Errore modifica lezione: ${e.toString()}');
    }
  }

  Future<void> deleteLezione(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(lezioneListProvider);
      await fetchLezioni();
    } catch (e) {
      print('Errore eliminazione lezione: ${e.toString()}');
    }
  }
}

// Provider
final lezioneControllerProvider =
    StateNotifierProvider<LezioneController, LezioneState>((ref) {
      return LezioneController(ref.watch(lezioneApiServiceProvider), ref);
    });

final lezioneListProvider = FutureProvider<List<Lezione>>((ref) {
  return ref.watch(lezioneApiServiceProvider).getAll();
});