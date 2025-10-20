import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/assenza.dart';
import '../../../../core/models/lezione.dart';
import '../../../assenze/providers/assenza_controller.dart';

// Classe helper per le opzioni di durata.
// Potrebbe essere spostata in un file di utility condiviso se usata altrove.
class DurataOption {
  final String label;
  final double value;
  DurataOption(this.label, this.value);
}

class ModificaAssenzaDialog extends ConsumerStatefulWidget {
  final Assenza assenza;
  final Lezione lezione;
  final BuildContext mainContext; // Per mostrare la SnackBar in modo sicuro

  const ModificaAssenzaDialog({
    super.key,
    required this.assenza,
    required this.lezione,
    required this.mainContext,
  });

  @override
  ConsumerState<ModificaAssenzaDialog> createState() =>
      _ModificaAssenzaDialogState();
}

class _ModificaAssenzaDialogState extends ConsumerState<ModificaAssenzaDialog> {
  final _formKey = GlobalKey<FormState>();
  double? _selectedDurata;
  late final List<DurataOption> _opzioniDurata;

  @override
  void initState() {
    super.initState();
    // Pre-seleziona la durata attuale dell'assenza
    _selectedDurata = widget.assenza.durata;
    // Genera la lista di opzioni di durata possibili per questa lezione
    _opzioniDurata = _generateDurataOptions(widget.lezione);
  }

  /// Genera le opzioni di durata (es. "30m", "1h", "1h 30m") basate sulla durata totale della lezione.
  List<DurataOption> _generateDurataOptions(Lezione lezione) {
    try {
      final inizio = DateTime.parse(
        '${lezione.data.split('T')[0]} ${lezione.oraInizio}',
      );
      final fine = DateTime.parse(
        '${lezione.data.split('T')[0]} ${lezione.oraFine}',
      );
      final durataTotaleMinuti = fine.difference(inizio).inMinutes;

      List<DurataOption> options = [];
      for (int i = 30; i <= durataTotaleMinuti; i += 30) {
        final durataInOre = i / 60.0;
        final ore = durataInOre.floor();
        final minuti = ((durataInOre - ore) * 60).round();
        String label =
            (ore > 0 ? '${ore}h ' : '') + (minuti > 0 ? '${minuti}m' : '');
        options.add(DurataOption(label.trim(), durataInOre));
      }
      return options;
    } catch (e) {
      print("Errore nella generazione delle opzioni di durata: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifica Durata Assenza'),
      content: Form(
        key: _formKey,
        child: DropdownButtonFormField<double>(
          value: _selectedDurata,
          hint: const Text('Seleziona durata *'),
          items: _opzioniDurata
              .map(
                (opt) =>
                    DropdownMenuItem(value: opt.value, child: Text(opt.label)),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedDurata = v),
          validator: (v) => v == null ? 'Obbligatorio' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annulla'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final dto = ModificaAssenzaRequestDTO(
                id: widget.assenza.id,
                durata: _selectedDurata!,
              );

              // Salva una referenza sicura allo ScaffoldMessenger
              final scaffoldMessenger = ScaffoldMessenger.of(
                widget.mainContext,
              );

              // Esegui l'operazione asincrona
              await ref
                  .read(assenzaControllerProvider.notifier)
                  .updateAssenzaByLezione(dto, widget.lezione.id);

              // Chiudi il dialogo solo dopo il completamento
              if (mounted) {
                Navigator.of(context).pop();
              }

              // Mostra la notifica di successo
              scaffoldMessenger.showSnackBar(
                const SnackBar(
                  content: Text('Assenza modificata con successo!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          child: const Text('Salva Modifiche'),
        ),
      ],
    );
  }
}
