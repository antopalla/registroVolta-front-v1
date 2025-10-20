import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart'; // <-- 1. AGGIUNGI QUESTO IMPORT
import '../api/auth_api_service.dart';
import '../services/storage_service.dart';

part 'auth_provider.g.dart'; // <-- 2. AGGIUNGI QUESTA DIRETTIVA 'PART'

// Lo stato rimane invariato
class AuthState {
  final bool isAuthenticated;
  final bool requiresPasswordChange;

  AuthState({required this.isAuthenticated, this.requiresPasswordChange = false});
}

@riverpod
class Auth extends _$Auth {
  @override
  AuthState build() {
    return AuthState(isAuthenticated: false);
  }

  Future<void> login(String username, String password) async {
    final authService = ref.read(authApiServiceProvider);
    final storageService = ref.read(storageServiceProvider);
    
    try {
      // 1. Esegui il login e ottieni il token
      final token = await authService.login(LoginRequestDTO(username: username, password: password));
      await storageService.saveToken(token);

      // 2. DECODIFICA IL TOKEN per leggere i claims (i dati al suo interno)
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

      // 3. Estrai il claim 'primoAccesso'. Se non esiste, assumi 'false' per sicurezza.
      final bool mustChangePassword = decodedToken['primoAccesso'] ?? false;

      // 4. Aggiorna lo stato dell'app con le informazioni dal token
      state = AuthState(
        isAuthenticated: true,
        requiresPasswordChange: mustChangePassword,
      );

    } catch (e) {
      state = AuthState(isAuthenticated: false);
      rethrow;
    }
  }

  // Questo metodo rimane invariato, serve per resettare lo stato dopo il cambio password
  void passwordChangedSuccessfully() {
    if (state.isAuthenticated) {
      state = AuthState(isAuthenticated: true, requiresPasswordChange: false);
    }
  }

  Future<void> logout() async {
    final storageService = ref.read(storageServiceProvider);
    await storageService.deleteToken();
    state = AuthState(isAuthenticated: false);
  }
}
