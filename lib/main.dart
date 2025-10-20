import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // Importa
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/router_service.dart';
import 'shared/theme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'RegistroVolta',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,

      // --- NUOVA CONFIGURAZIONE ---
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('it', 'IT'), // Supporto per l'italiano
      ],

      routerConfig: router,
    );
  }
}
