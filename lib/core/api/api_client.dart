// lib/core/api/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

final apiClientProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8080',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        // ==================== NUOVA LOGICA ====================

        // 1. Definiamo una lista di rotte "pubbliche" che non richiedono un token.
        const publicRoutes = [
          '/login',
          // Aggiungi qui altre eventuali rotte pubbliche, es: '/register', '/forgot-password'
        ];

        // 2. Controlliamo se il path della richiesta corrente è tra quelle pubbliche.
        if (publicRoutes.contains(options.path)) {
          // Se la rotta è pubblica, inviamo la richiesta così com'è, senza token.
          return handler.next(options);
        }

        // 3. Se la rotta NON è pubblica, procediamo con la logica di prima.
        final storageService = ref.read(storageServiceProvider);
        final token = await storageService.getToken();

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        // ======================================================

        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        // ... la logica di gestione errori rimane invariata ...
        if (e.response?.statusCode == 401) {
          print('Token scaduto o non valido.');
        }
        return handler.next(e);
      },
    ),
  );

  return dio;
});
