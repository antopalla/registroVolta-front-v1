import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/tutor_api_service.dart';
import '../../../core/models/studente.dart'; // Riutilizziamo il DTO delle credenziali
import '../../../core/models/tutor.dart';

// 1. Definizione degli Stati
abstract class TutorState {}
class TutorInitial extends TutorState {}
class TutorLoading extends TutorState {}
class TutorLoaded extends TutorState {
  final List<Tutor> tutor;
  TutorLoaded(this.tutor);
}
class TutorError extends TutorState {
  final String message;
  TutorError(this.message);
}

// 2. Il Controller (StateNotifier)
class TutorController extends StateNotifier<TutorState> {
  final TutorApiService _apiService;

  final Ref _ref;
  TutorController(this._apiService, this._ref) : super(TutorInitial()) {
    fetchTutor();
  }

  Future<void> fetchTutor() async {
    try {
      state = TutorLoading();
      final tutor = await _apiService.getAll();
      state = TutorLoaded(tutor);
    } catch (e) {
      state = TutorError('Impossibile caricare i tutor: ${e.toString()}');
    }
  }

  Future<UsernamePasswordResponseDTO?> addTutor(AggiungiTutorRequestDTO tutor) async {
    try {
      final credentials = await _apiService.aggiungi(tutor);
      await fetchTutor();
      _ref.invalidate(tutorListProvider);
      return credentials;
    } catch (e) {
      print('Errore aggiunta tutor: ${e.toString()}');
      return null;
    }
  }

  Future<void> updateTutor(ModificaTutorRequestDTO tutor) async {
    try {
      await _apiService.modifica(tutor);
      _ref.invalidate(tutorListProvider);
      await fetchTutor();
    } catch (e) {
      print('Errore modifica tutor: ${e.toString()}');
    }
  }

  Future<void> deleteTutor(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(tutorListProvider);
      await fetchTutor();
    } catch (e) {
      print('Errore eliminazione tutor: ${e.toString()}');
    }
  }
}

// 3. Il Provider
final tutorControllerProvider = StateNotifierProvider<TutorController, TutorState>((ref) {
  return TutorController(ref.watch(tutorApiServiceProvider), ref);
});

final tutorListProvider = FutureProvider<List<Tutor>>((ref) {
  return ref.watch(tutorApiServiceProvider).getAll();
});
