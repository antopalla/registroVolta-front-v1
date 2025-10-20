import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/sede_api_service.dart';
import '../../../core/models/sede.dart';

// 1. Definizione degli Stati
abstract class SedeState {}

class SedeInitial extends SedeState {}

class SedeLoading extends SedeState {}

class SedeLoaded extends SedeState {
  final List<Sede> sedi;
  SedeLoaded(this.sedi);
}

class SedeError extends SedeState {
  final String message;
  SedeError(this.message);
}

// 2. Il Controller (StateNotifier)
class SedeController extends StateNotifier<SedeState> {
  final SedeApiService _apiService;
  final Ref _ref;

  SedeController(this._apiService, this._ref) : super(SedeInitial()) {
    fetchSedi();
  }

  Future<void> fetchSedi() async {
    try {
      state = SedeLoading();
      final sedi = await _apiService.getAll();
      state = SedeLoaded(sedi);
    } catch (e) {
      state = SedeError('Impossibile caricare le sedi: ${e.toString()}');
    }
  }

  Future<void> addSede(AggiungiSedeRequestDTO sede) async {
    try {
      await _apiService.aggiungi(sede);
      _ref.invalidate(sedeListProvider);
      await fetchSedi(); // Ricarica la lista per mostrare la nuova sede
    } catch (e) {
      print('Errore aggiunta sede: ${e.toString()}');
    }
  }

  Future<void> updateSede(ModificaSedeRequestDTO sede) async {
    try {
      await _apiService.modifica(sede);
      _ref.invalidate(sedeListProvider);
      await fetchSedi();
    } catch (e) {
      print('Errore modifica sede: ${e.toString()}');
    }
  }

  Future<void> deleteSede(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(sedeListProvider);
      await fetchSedi();
    } catch (e) {
      print('Errore eliminazione sede: ${e.toString()}');
    }
  }
}

// 3. Il Provider
final sedeControllerProvider = StateNotifierProvider<SedeController, SedeState>(
  (ref) {
    return SedeController(ref.watch(sedeApiServiceProvider), ref);
  },
);

final sedeListProvider = FutureProvider<List<Sede>>((ref) {
  return ref.watch(sedeApiServiceProvider).getAll();
});
