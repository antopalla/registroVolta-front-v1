import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/lezione_api_service.dart';
import '../../../core/api/modulo_api_service.dart';
import '../../../core/models/lezione.dart';
import '../../../core/models/modulo.dart';

// Stati
class RegistroState {
  final AsyncValue<List<Lezione>> lezioni;
  RegistroState({this.lezioni = const AsyncValue.loading()});
  RegistroState copyWith({AsyncValue<List<Lezione>>? lezioni}) {
    return RegistroState(lezioni: lezioni ?? this.lezioni);
  }
}

// Controller
class RegistroController extends StateNotifier<RegistroState> {
  final LezioneApiService _lezioneApi;
  RegistroController(this._lezioneApi) : super(RegistroState());

  Future<void> getLezioni(int idCorso, DateTime data) async {
    state = state.copyWith(lezioni: const AsyncValue.loading());
    try {
      final lezioni = await _lezioneApi.getByCorsoAndData(idCorso, data);
      state = state.copyWith(lezioni: AsyncValue.data(lezioni));
    } catch (e, s) {
      state = state.copyWith(lezioni: AsyncValue.error(e, s));
    }
  }
}

final registroControllerProvider =
    StateNotifierProvider<RegistroController, RegistroState>((ref) {
      return RegistroController(ref.watch(lezioneApiServiceProvider));
    });

// Provider.family per i moduli filtrati per corso (usato dai TUTOR)
final moduliByCorsoProvider = FutureProvider.family<List<Modulo>, int>((
  ref,
  idCorso,
) {
  return ref.watch(moduloApiServiceProvider).getAllByCorso(idCorso);
});

// --- NUOVO PROVIDER ---
// Provider per i moduli del docente autenticato (usato dai DOCENTI)
final moduliByDocenteProvider = FutureProvider<List<Modulo>>((ref) {
  return ref.watch(moduloApiServiceProvider).getAllByDocente();
});
