import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/assenza.dart';
import '../../../../core/models/lezione.dart';
import '../../../../core/models/studente.dart';
import '../../../lezioni/providers/lezione_controller.dart';
import '../../../studenti/providers/studenti_controller.dart'; // Aggiunto per studenteListProvider
import '../../providers/assenza_controller.dart';

// Classe helper per le opzioni di durata
class DurataOption {
  final String label;
  final double value;
  DurataOption(this.label, this.value);
}

class AssenzaPage extends ConsumerStatefulWidget {
  const AssenzaPage({super.key});

  @override
  ConsumerState<AssenzaPage> createState() => _AssenzaPageState();
}

class _AssenzaPageState extends ConsumerState<AssenzaPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assenzaControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Assenze'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(assenzaControllerProvider.notifier).fetchAssenze(),
        child: Center(
          child: switch (state) {
            AssenzaInitial() ||
            AssenzaLoading() => const CircularProgressIndicator(),
            AssenzaError(message: final msg) => Text('Errore: $msg'),
            AssenzaLoaded(assenze: final assenze) =>
              assenze.isEmpty
                  ? const Text('Nessuna assenza registrata.')
                  : _buildAssenzeTableLayout(assenze, context, ref),
            AssenzaState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditAssenzaDialog(context, ref),
        tooltip: 'Aggiungi Assenza',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAssenzeTableLayout(
    List<Assenza> assenze,
    BuildContext context,
    WidgetRef ref,
  ) {
    // Carichiamo le liste per mappare gli ID ai nomi
    final studentiList = ref.watch(studenteListProvider);
    final lezioniList = ref.watch(lezioneListProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 700;

        if (isDesktop) {
          return SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Studente')),
                DataColumn(label: Text('Lezione')),
                DataColumn(label: Text('Durata')),
                DataColumn(label: Text('Azioni')),
              ],
              rows: assenze.map((assenza) {
                // Mapping ID -> Nome
                final studente = studentiList.asData?.value.firstWhere(
                  (s) => s.id == assenza.idStudente,
                  orElse: () => Studente(
                    id: 0,
                    nome: 'N/D',
                    cognome: '',
                    username: '',
                    ruolo: '',
                  ),
                );
                final lezione = lezioniList.asData?.value.firstWhere(
                  (l) => l.id == assenza.idLezione,
                  orElse: () => Lezione(
                    id: 0,
                    data: '',
                    oraInizio: '',
                    oraFine: '',
                    descrizione: 'N/D',
                    idCorso: 0,
                    idDocente: 0,
                    idModulo: 0,
                  ),
                );

                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        '${studente?.nome ?? ''} ${studente?.cognome ?? ''}',
                      ),
                    ),
                    DataCell(Text(lezione?.descrizione ?? '...')),
                    DataCell(Text('${assenza.durata} h')),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                            ),
                            onPressed: () => _showAddOrEditAssenzaDialog(
                              context,
                              ref,
                              assenza: assenza,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => ref
                                .read(assenzaControllerProvider.notifier)
                                .deleteAssenza(assenza.id),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          );
        } else {
          return ListView.builder(
            itemCount: assenze.length,
            itemBuilder: (context, index) {
              final assenza = assenze[index];
              final studente = studentiList.asData?.value.firstWhere(
                (s) => s.id == assenza.idStudente,
                orElse: () => Studente(
                  id: 0,
                  nome: 'N/D',
                  cognome: '',
                  username: '',
                  ruolo: '',
                ),
              );
              return Card(
                child: ListTile(
                  title: Text(
                    '${studente?.nome ?? ''} ${studente?.cognome ?? ''}',
                  ),
                  subtitle: Text('Durata: ${assenza.durata} h'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditAssenzaDialog(
                          context,
                          ref,
                          assenza: assenza,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(assenzaControllerProvider.notifier)
                            .deleteAssenza(assenza.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }

  void _showAddOrEditAssenzaDialog(
    BuildContext context,
    WidgetRef ref, {
    Assenza? assenza,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = assenza != null;

    int? selectedLezioneId = assenza?.idLezione;
    int? selectedStudenteId = assenza?.idStudente;
    double? selectedDurata = assenza?.durata;

    List<DurataOption> opzioniDurata = [];

    String formatDurata(double durata) {
      if (durata == 0) return '0m';
      final ore = durata.floor();
      final minuti = ((durata - ore) * 60).round();
      if (ore > 0 && minuti > 0) return '${ore}h ${minuti}m';
      if (ore > 0) return '${ore}h';
      return '${minuti}m';
    }

    void generateDurataOptions(Lezione lezione) {
      try {
        final inizio = DateTime.parse(
          '${lezione.data.split('T')[0]} ${lezione.oraInizio}',
        );
        final fine = DateTime.parse(
          '${lezione.data.split('T')[0]} ${lezione.oraFine}',
        );
        final durataTotaleMinuti = fine.difference(inizio).inMinutes;

        opzioniDurata.clear();
        for (int i = 30; i <= durataTotaleMinuti; i += 30) {
          final durataInOre = i / 60.0;
          opzioniDurata.add(
            DurataOption(formatDurata(durataInOre), durataInOre),
          );
        }
      } catch (e) {
        opzioniDurata = [];
      }
    }

    if (isEditing) {
      final lezioni = ref.read(lezioneListProvider).asData?.value;
      if (lezioni != null) {
        final lezioneAssociata = lezioni.firstWhere(
          (l) => l.id == selectedLezioneId,
        );
        generateDurataOptions(lezioneAssociata);
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (stfContext, stfSetState) {
            return AlertDialog(
              title: Text(isEditing ? 'Modifica Assenza' : 'Aggiungi Assenza'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isEditing)
                        Consumer(
                          builder: (context, ref, child) {
                            return ref
                                .watch(studenteListProvider)
                                .when(
                                  data: (studenti) =>
                                      DropdownButtonFormField<int>(
                                        value: selectedStudenteId,
                                        hint: const Text('Studente *'),
                                        items: studenti
                                            .map(
                                              (s) => DropdownMenuItem(
                                                value: s.id,
                                                child: Text(
                                                  '${s.nome} ${s.cognome}',
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (v) => stfSetState(
                                          () => selectedStudenteId = v,
                                        ),
                                        validator: (v) =>
                                            v == null ? 'Obbligatorio' : null,
                                      ),
                                  loading: () =>
                                      const CircularProgressIndicator(),
                                  error: (e, s) => const Text('Errore'),
                                );
                          },
                        ),
                      if (!isEditing) const SizedBox(height: 16),
                      if (!isEditing)
                        Consumer(
                          builder: (context, ref, child) {
                            return ref
                                .watch(lezioneListProvider)
                                .when(
                                  data: (lezioni) =>
                                      DropdownButtonFormField<int>(
                                        value: selectedLezioneId,
                                        hint: const Text('Lezione *'),
                                        items: lezioni.map((l) {
                                          final data = DateFormat(
                                            'dd/MM',
                                          ).format(DateTime.parse(l.data));
                                          return DropdownMenuItem(
                                            value: l.id,
                                            child: Text(
                                              '${l.descrizione} - $data',
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (v) {
                                          stfSetState(() {
                                            selectedLezioneId = v;
                                            selectedDurata = null;
                                            if (v != null) {
                                              final lezioneScelta = lezioni
                                                  .firstWhere((l) => l.id == v);
                                              generateDurataOptions(
                                                lezioneScelta,
                                              );
                                            } else {
                                              opzioniDurata = [];
                                            }
                                          });
                                        },
                                        validator: (v) =>
                                            v == null ? 'Obbligatorio' : null,
                                      ),
                                  loading: () =>
                                      const CircularProgressIndicator(),
                                  error: (e, s) => const Text('Errore'),
                                );
                          },
                        ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<double>(
                        value: selectedDurata,
                        hint: const Text('Durata Assenza *'),
                        items: selectedLezioneId != null
                            ? opzioniDurata
                                  .map(
                                    (opt) => DropdownMenuItem(
                                      value: opt.value,
                                      child: Text(opt.label),
                                    ),
                                  )
                                  .toList()
                            : [],
                        onChanged: (v) => stfSetState(() => selectedDurata = v),
                        validator: (v) => v == null ? 'Obbligatorio' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annulla'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final notifier = ref.read(
                        assenzaControllerProvider.notifier,
                      );
                      if (isEditing) {
                        final dto = ModificaAssenzaRequestDTO(
                          id: assenza!.id,
                          durata: selectedDurata!,
                        );
                        notifier.updateAssenza(dto);
                      } else {
                        final dto = AggiungiAssenzaRequestDTO(
                          durata: selectedDurata!,
                          idStudente: selectedStudenteId!,
                          idLezione: selectedLezioneId!,
                        );
                        notifier.addAssenza(dto);
                      }
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
