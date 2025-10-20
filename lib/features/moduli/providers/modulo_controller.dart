import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/modulo_api_service.dart';
import '../../../core/models/modulo.dart';

// 1. Definizione degli Stati
abstract class ModuloState {}

class ModuloInitial extends ModuloState {}

class ModuloLoading extends ModuloState {}

class ModuloLoaded extends ModuloState {
  final List<Modulo> moduli;
  ModuloLoaded(this.moduli);
}

class ModuloError extends ModuloState {
  final String message;
  ModuloError(this.message);
}

// 2. Il Controller (StateNotifier)
class ModuloController extends StateNotifier<ModuloState> {
  final ModuloApiService _apiService;
  final Ref _ref;

  ModuloController(this._apiService, this._ref) : super(ModuloInitial()) {
    fetchModuli();
  }

  Future<void> fetchModuli() async {
    try {
      state = ModuloLoading();
      final moduli = await _apiService.getAll();
      state = ModuloLoaded(moduli);
    } catch (e) {
      state = ModuloError('Impossibile caricare i moduli: ${e.toString()}');
    }
  }

  Future<void> addModulo(AggiungiModuloRequestDTO modulo) async {
    try {
      await _apiService.aggiungi(modulo);
      _ref.invalidate(moduloListProvider);
      await fetchModuli();
    } catch (e) {
      print('Errore aggiunta modulo: ${e.toString()}');
    }
  }

  Future<void> updateModulo(ModificaModuloRequestDTO modulo) async {
    try {
      await _apiService.modifica(modulo);
      _ref.invalidate(moduloListProvider);
      await fetchModuli();
    } catch (e) {
      print('Errore modifica modulo: ${e.toString()}');
    }
  }

  Future<void> deleteModulo(int id) async {
    try {
      await _apiService.elimina(id);
      _ref.invalidate(moduloListProvider);
      await fetchModuli();
    } catch (e) {
      print('Errore eliminazione modulo: ${e.toString()}');
    }
  }
}

// 3. Il Provider
final moduloControllerProvider =
    StateNotifierProvider<ModuloController, ModuloState>((ref) {
      return ModuloController(ref.watch(moduloApiServiceProvider), ref);
    });

final moduloListProvider = FutureProvider<List<Modulo>>((ref) {
  return ref.watch(moduloApiServiceProvider).getAll();
});
