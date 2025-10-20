import 'package:flutter_riverpod/flutter_riverpod.dart';

// Un enum per definire le modalità di visualizzazione possibili in modo sicuro.
enum ViewMode { dashboard, admin }

/// Questo provider tiene traccia della modalità di visualizzazione corrente.
/// L'applicazione inizia sempre in modalità 'dashboard'.
/// L'admin potrà cambiarla in 'admin' per accedere al pannello di controllo.
final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.dashboard);

