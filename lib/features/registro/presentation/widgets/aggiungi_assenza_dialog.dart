import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/assenza.dart';
import '../../../../core/models/lezione.dart';
import '../../../../core/models/studente.dart';
import '../../../assenze/providers/assenza_controller.dart';

// Classe helper per le opzioni di durata, definita a livello di file
class _DurataOption {
  final String label;
  final double value;
  _DurataOption(this.label, this.value);
}

class AggiungiAssenzaDialog extends ConsumerStatefulWidget {
  final Studente studente;
  final Lezione lezione;

  const AggiungiAssenzaDialog({
    super.key,
    required this.studente,
    required this.lezione, required BuildContext mainContext,
  });

  @override
  ConsumerState<AggiungiAssenzaDialog> createState() =>
      _AggiungiAssenzaDialogState();
}

class _AggiungiAssenzaDialogState extends ConsumerState<AggiungiAssenzaDialog> {
  final _formKey = GlobalKey<FormState>();
  double? _selectedDurata;
  late final List<_DurataOption> _opzioniDurata;

  @override
  void initState() {
    super.initState();
    _opzioniDurata = _generateDurataOptions(widget.lezione);
  }

  List<_DurataOption> _generateDurataOptions(Lezione lezione) {
    try {
      final inizio = DateTime.parse(
        '${lezione.data.split('T')[0]} ${lezione.oraInizio}',
      );
      final fine = DateTime.parse(
        '${lezione.data.split('T')[0]} ${lezione.oraFine}',
      );
      final durataTotaleMinuti = fine.difference(inizio).inMinutes;

      List<_DurataOption> options = [];
      for (int i = 30; i <= durataTotaleMinuti; i += 30) {
        final durataInOre = i / 60.0;
        final ore = durataInOre.floor();
        final minuti = ((durataInOre - ore) * 60).round();
        String label =
            (ore > 0 ? '${ore}h ' : '') + (minuti > 0 ? '${minuti}m' : '');
        options.add(_DurataOption(label.trim(), durataInOre));
      }
      return options;
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Segna Assenza per ${widget.studente.nome}'),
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
          // === LA CORREZIONE DEFINITIVA È QUI ===
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final dto = AggiungiAssenzaRequestDTO(
                durata: _selectedDurata!,
                idStudente: widget.studente.id,
                idLezione: widget.lezione.id,
              );

              // 1. Salva una referenza allo ScaffoldMessenger prima di chiudere il dialogo
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              // 2. Esegui l'operazione asincrona e attendi il suo completamento
              await ref
                  .read(assenzaControllerProvider.notifier)
                  .addAssenza(dto);

              // 3. SOLO ORA, chiudi il dialogo
              if (mounted) {
                Navigator.of(context).pop();
              }

              // 4. Mostra la SnackBar usando la referenza salvata, che è ancora valida
              scaffoldMessenger.showSnackBar(
                const SnackBar(
                  content: Text('Assenza registrata con successo!'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          child: const Text('Salva Assenza'),
        ),
      ],
    );
  }
}
