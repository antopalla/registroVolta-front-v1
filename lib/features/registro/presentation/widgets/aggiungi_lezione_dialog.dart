import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/lezione.dart';
import '../../../../core/providers/token_provider.dart';
import '../../../docenti/providers/docente_controller.dart';
import '../../../lezioni/providers/lezione_controller.dart';
import '../../providers/registro_controller.dart';

class AggiungiLezioneDialog extends ConsumerStatefulWidget {
  final DateTime dataSelezionata;
  final int corsoSelezionatoId;

  const AggiungiLezioneDialog({
    super.key,
    required this.dataSelezionata,
    required this.corsoSelezionatoId,
  });

  @override
  ConsumerState<AggiungiLezioneDialog> createState() =>
      _AggiungiLezioneDialogState();
}

class _AggiungiLezioneDialogState extends ConsumerState<AggiungiLezioneDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descrizioneController = TextEditingController();

  String? _oraInizioSelezionata;
  String? _oraFineSelezionata;
  int? _selectedModuloId;
  int? _selectedDocenteId;

  late final List<String> _orari;

  @override
  void initState() {
    super.initState();
    _orari = List.generate(27, (index) {
      final hour = 7 + (index / 2).floor();
      final minute = (index % 2) * 30;
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    });
  }

  @override
  void dispose() {
    _descrizioneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ruolo = ref.watch(decodedTokenProvider).asData?.value['ruolo'] ?? '';

    final moduliProvider = ruolo == 'DOCENTE'
        ? ref.watch(moduliByDocenteProvider)
        : ref.watch(moduliByCorsoProvider(widget.corsoSelezionatoId));

    return AlertDialog(
      title: const Text('Aggiungi Nuova Lezione'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _oraInizioSelezionata,
                        hint: const Text('Ora Inizio *'),
                        items: _orari
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _oraInizioSelezionata = v),
                        validator: (v) => v == null ? 'Obbligatorio' : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _oraFineSelezionata,
                        hint: const Text('Ora Fine *'),
                        items: _orari
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _oraFineSelezionata = v),
                        validator: (v) {
                          if (v == null) return 'Obbligatorio';
                          if (_oraInizioSelezionata != null &&
                              v.compareTo(_oraInizioSelezionata!) <= 0) {
                            return 'Deve essere dopo l\'inizio';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descrizioneController,
                  decoration: const InputDecoration(
                    labelText: 'Descrizione / Argomento *',
                  ),
                  maxLines: 3,
                  validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                ),
                const SizedBox(height: 16),

                moduliProvider.when(
                  data: (moduli) => DropdownButtonFormField<int>(
                    value: _selectedModuloId,
                    hint: const Text('Modulo *'),
                    isExpanded: true,
                    items: moduli
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(
                              m.denominazione,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedModuloId = v),
                    validator: (v) => v == null ? 'Obbligatorio' : null,
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, s) =>
                      const Text('Errore nel caricamento dei moduli'),
                ),
                const SizedBox(height: 16),

                if (ruolo == 'TUTOR')
                  Consumer(
                    builder: (context, ref, child) {
                      final docentiAsync = ref.watch(docenteListProvider);
                      return docentiAsync.when(
                        data: (docenti) => DropdownButtonFormField<int>(
                          value: _selectedDocenteId,
                          hint: const Text('Docente *'),
                          isExpanded: true,
                          items: docenti
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d.id,
                                  child: Text(
                                    '${d.nome} ${d.cognome}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedDocenteId = v),
                          validator: (v) => v == null ? 'Obbligatorio' : null,
                        ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, s) =>
                            const Text('Errore nel caricamento dei docenti'),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annulla'),
        ),
        ElevatedButton(
          // === LA CORREZIONE È QUI ===
          // 1. La funzione diventa async
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final dataISO = DateFormat(
                'yyyy-MM-dd',
              ).format(widget.dataSelezionata);
              final oraInizioPerBackend = '$_oraInizioSelezionata:00';
              final oraFinePerBackend = '$_oraFineSelezionata:00';

              final claims = ref.read(decodedTokenProvider).asData?.value;
              final idDocenteDaUsare = ruolo == 'DOCENTE'
                  ? (claims?['id'] as int?)
                  : _selectedDocenteId;

              if (idDocenteDaUsare == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'ID Docente non trovato. Impossibile salvare.',
                    ),
                  ),
                );
                return;
              }

              final dto = AggiungiLezioneRequestDTO(
                data: dataISO,
                oraInizio: oraInizioPerBackend,
                oraFine: oraFinePerBackend,
                descrizione: _descrizioneController.text,
                idCorso: widget.corsoSelezionatoId,
                idDocente: idDocenteDaUsare,
                idModulo: _selectedModuloId!,
              );

              // 2. Attendiamo (await) il completamento dell'operazione asincrona
              await ref
                  .read(lezioneControllerProvider.notifier)
                  .addLezione(dto);

              // 3. Ricarichiamo le lezioni del giorno
              ref
                  .read(registroControllerProvider.notifier)
                  .getLezioni(
                    widget.corsoSelezionatoId,
                    widget.dataSelezionata,
                  );

              // 4. SOLO ORA, dopo che tutto è finito, chiudiamo il dialogo
              if (mounted) {
                Navigator.of(context).pop();
              }
            }
          },
          child: const Text('Salva Lezione'),
        ),
      ],
    );
  }
}
