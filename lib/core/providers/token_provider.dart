import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';

/// Questo provider decodifica il token JWT e fornisce i suoi "claim" come una mappa.
/// Si aggiorna solo quando lo stato di autenticazione cambia.
final decodedTokenProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  // Crea una dipendenza dallo stato di autenticazione.
  // Se l'utente fa logout, questo provider verrà invalidato.
  final authState = ref.watch(authProvider);

  if (authState.isAuthenticated) {
    final storage = ref.read(storageServiceProvider);
    final token = await storage.getToken();
    if (token != null) {
      try {
        // Decodifica il token e restituisce i dati
        return JwtDecoder.decode(token);
      } catch (e) {
        throw Exception('Token non valido o malformato.');
      }
    }
  }

  // Se l'utente non è autenticato o non c'è un token, restituisce una mappa vuota.
  return {};
});
