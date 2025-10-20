import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/view_mode_provider.dart';
import '../../../dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../../dashboard/presentation/pages/docente_tutor_dashboard_page.dart';
import '../../../dashboard/presentation/pages/studente_dashboard_page.dart';
import '../../../../core/providers/token_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Osserviamo sia il ruolo dell'utente che la modalità di visualizzazione corrente.
    final viewMode = ref.watch(viewModeProvider);
    final claims = ref.watch(decodedTokenProvider).asData?.value ?? {};
    final String ruolo = claims['ruolo'] ?? '';

    // Se l'utente è un ADMIN e ha attivato la modalità 'amministrazione',
    // mostriamo la dashboard di amministrazione.
    if (viewMode == ViewMode.admin && ruolo == 'ADMIN') {
      return const AdminDashboardPage();
    }

    // In tutti gli altri casi, mostriamo la dashboard standard per il ruolo.
    switch (ruolo) {
      case 'ADMIN': // Anche l'admin di default vede la dashboard normale.
      case 'TUTOR':
      case 'DOCENTE':
        return const DocenteTutorDashboardPage();
      case 'STUDENTE':
        return const StudenteDashboardPage();
      default:
        // Mostra un caricamento mentre il ruolo non è ancora disponibile.
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
  }
}
