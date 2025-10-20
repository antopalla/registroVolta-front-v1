import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/docente.dart';
import '../../../../core/models/lezione.dart';
import '../../../../core/models/modulo.dart';
import '../../../corsi/providers/corsi_controller.dart';
import '../../../docenti/providers/docente_controller.dart';
import '../../../moduli/providers/modulo_controller.dart';
import '../../providers/lezione_controller.dart';

class LezionePage extends ConsumerStatefulWidget {
  const LezionePage({super.key});

  @override
  ConsumerState<LezionePage> createState() => _LezionePageState();
}

class _LezionePageState extends ConsumerState<LezionePage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lezioneControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Lezioni'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(lezioneControllerProvider.notifier).fetchLezioni(),
        child: Center(
          child: switch (state) {
            LezioneInitial() ||
            LezioneLoading() => const CircularProgressIndicator(),
            LezioneError(message: final msg) => Text('Errore: $msg'),
            LezioneLoaded(lezioni: final lezioni) =>
              lezioni.isEmpty
                  ? const Text('Nessuna lezione trovata. Aggiungine una nuova!')
                  : _buildLezioniTableLayout(lezioni, context, ref),
            LezioneState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditLezioneDialog(context, ref),
        tooltip: 'Aggiungi Lezione',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Costruisce un layout reattivo: DataTable per desktop, ListView per mobile.
  Widget _buildLezioniTableLayout(
    List<Lezione> lezioni,
    BuildContext context,
    WidgetRef ref,
  ) {
    final corsiList = ref.watch(corsiListProvider);
    final docentiList = ref.watch(docenteListProvider);
    final moduliList = ref.watch(moduloListProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 800;
        if (isDesktop) {
          return SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Data')),
                DataColumn(label: Text('Orario')),
                DataColumn(label: Text('Modulo')),
                DataColumn(label: Text('Docente')),
                DataColumn(label: Text('Azioni')),
              ],
              rows: lezioni.map((lezione) {
                final moduloDenominazione = moduliList.asData?.value
                    .firstWhere(
                      (m) => m.id == lezione.idModulo,
                      orElse: () => Modulo(
                        id: 0,
                        denominazione: 'N/A',
                        idCorso: 0,
                        idDocente: 0,
                      ),
                    )
                    .denominazione;
                final docente = docentiList.asData?.value.firstWhere(
                  (d) => d.id == lezione.idDocente,
                  orElse: () =>
                      Docente(id: 0, nome: 'N/A', cognome: '', username: ''),
                );
                final docenteNome = '${docente?.nome} ${docente?.cognome}';

                // === LA CORREZIONE È QUI ===
                // Combiniamo data e ora prima del parsing per evitare errori.
                String dataFormatted = 'Err';
                String oraInizioFormatted = 'Err';
                String oraFineFormatted = 'Err';
                try {
                  // Il backend potrebbe inviare la data con l'ora a mezzanotte, la normalizziamo.
                  final dataBase = lezione.data.split('T')[0];
                  dataFormatted = DateFormat(
                    'dd/MM/yyyy',
                  ).format(DateTime.parse(dataBase));
                  oraInizioFormatted = DateFormat(
                    'HH:mm',
                  ).format(DateTime.parse('$dataBase ${lezione.oraInizio}'));
                  oraFineFormatted = DateFormat(
                    'HH:mm',
                  ).format(DateTime.parse('$dataBase ${lezione.oraFine}'));
                } catch (e) {
                  print('Errore di parsing data/ora: $e');
                }

                return DataRow(
                  cells: [
                    DataCell(Text(dataFormatted)),
                    DataCell(Text('$oraInizioFormatted - $oraFineFormatted')),
                    DataCell(Text(moduloDenominazione ?? '...')),
                    DataCell(Text(docenteNome)),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                            ),
                            onPressed: () => _showAddOrEditLezioneDialog(
                              context,
                              ref,
                              lezione: lezione,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => ref
                                .read(lezioneControllerProvider.notifier)
                                .deleteLezione(lezione.id),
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
            itemCount: lezioni.length,
            itemBuilder: (context, index) {
              final lezione = lezioni[index];
              final moduloDenominazione = moduliList.asData?.value
                  .firstWhere(
                    (m) => m.id == lezione.idModulo,
                    orElse: () => Modulo(
                      id: 0,
                      denominazione: 'N/A',
                      idCorso: 0,
                      idDocente: 0,
                    ),
                  )
                  .denominazione;

              // === LA CORREZIONE È ANCHE QUI ===
              String dataFormatted = 'Err';
              String oraInizioFormatted = 'Err';
              String oraFineFormatted = 'Err';
              try {
                final dataBase = lezione.data.split('T')[0];
                dataFormatted = DateFormat(
                  'dd/MM/yyyy',
                ).format(DateTime.parse(dataBase));
                oraInizioFormatted = DateFormat(
                  'HH:mm',
                ).format(DateTime.parse('$dataBase ${lezione.oraInizio}'));
                oraFineFormatted = DateFormat(
                  'HH:mm',
                ).format(DateTime.parse('$dataBase ${lezione.oraFine}'));
              } catch (e) {
                print('Errore di parsing data/ora: $e');
              }

              return Card(
                child: ListTile(
                  title: Text(moduloDenominazione ?? '...'),
                  subtitle: Text(
                    '$dataFormatted | $oraInizioFormatted - $oraFineFormatted',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditLezioneDialog(
                          context,
                          ref,
                          lezione: lezione,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(lezioneControllerProvider.notifier)
                            .deleteLezione(lezione.id),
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

  /// Mostra il dialogo per aggiungere o modificare una lezione.
  void _showAddOrEditLezioneDialog(
    BuildContext context,
    WidgetRef ref, {
    Lezione? lezione,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = lezione != null;

    final descrizioneController = TextEditingController(
      text: lezione?.descrizione ?? '',
    );
    final dataController = TextEditingController(
      text: lezione != null
          ? DateFormat('dd/MM/yyyy').format(DateTime.parse(lezione.data))
          : '',
    );

    DateTime? selectedDate = lezione != null
        ? DateTime.parse(lezione.data)
        : null;
    String? oraInizioSelezionata = lezione != null
        ? lezione.oraInizio.substring(0, 5)
        : null;
    String? oraFineSelezionata = lezione != null
        ? lezione.oraFine.substring(0, 5)
        : null;
    int? selectedCorsoId = lezione?.idCorso;
    int? selectedDocenteId = lezione?.idDocente;
    int? selectedModuloId = lezione?.idModulo;

    // Genera la lista di orari a intervalli di 30 minuti
    final List<String> orari = List.generate(27, (index) {
      final hour = 7 + (index / 2).floor();
      final minute = (index % 2) * 30;
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    });

    // Funzione helper per il DatePicker
    Future<void> selectDate(
      BuildContext dialogContext,
      Function(VoidCallback) setStateFunc,
    ) async {
      final DateTime? picked = await showDatePicker(
        context: dialogContext,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now(), // Non permette di selezionare date future
        locale: const Locale('it', 'IT'),
      );
      if (picked != null && picked != selectedDate) {
        setStateFunc(() {
          selectedDate = picked;
          dataController.text = DateFormat('dd/MM/yyyy').format(picked);
        });
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Usiamo uno StatefulBuilder per gestire lo stato locale del dialogo (es. orari)
        return StatefulBuilder(
          builder: (stfContext, stfSetState) {
            return AlertDialog(
              title: Text(isEditing ? 'Modifica Lezione' : 'Aggiungi Lezione'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: dataController,
                        decoration: InputDecoration(
                          labelText: 'Data *',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () =>
                                selectDate(dialogContext, stfSetState),
                          ),
                        ),
                        readOnly: true,
                        onTap: () => selectDate(dialogContext, stfSetState),
                        validator: (v) =>
                            v!.isEmpty ? 'La data è obbligatoria' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: oraInizioSelezionata,
                        hint: const Text('Ora Inizio *'),
                        items: orari
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            stfSetState(() => oraInizioSelezionata = v),
                        validator: (v) => v == null ? 'Obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: oraFineSelezionata,
                        hint: const Text('Ora Fine *'),
                        items: orari
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            stfSetState(() => oraFineSelezionata = v),
                        validator: (v) {
                          if (v == null) return 'Obbligatorio';
                          if (oraInizioSelezionata != null &&
                              v.compareTo(oraInizioSelezionata!) <= 0) {
                            return 'Deve essere dopo l\'ora di inizio';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descrizioneController,
                        decoration: const InputDecoration(
                          labelText: 'Descrizione *',
                        ),
                        maxLines: 3,
                        validator: (v) => v!.isEmpty ? 'Obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      Consumer(
                        builder: (context, ref, child) {
                          return ref
                              .watch(corsiListProvider)
                              .when(
                                data: (data) => DropdownButtonFormField<int>(
                                  value: selectedCorsoId,
                                  hint: const Text('Corso *'),
                                  items: data
                                      .map(
                                        (i) => DropdownMenuItem(
                                          value: i.id,
                                          child: Text(i.nome),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      stfSetState(() => selectedCorsoId = v),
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
                      Consumer(
                        builder: (context, ref, child) {
                          return ref
                              .watch(docenteListProvider)
                              .when(
                                data: (data) => DropdownButtonFormField<int>(
                                  value: selectedDocenteId,
                                  hint: const Text('Docente *'),
                                  items: data
                                      .map(
                                        (i) => DropdownMenuItem(
                                          value: i.id,
                                          child: Text('${i.nome} ${i.cognome}'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      stfSetState(() => selectedDocenteId = v),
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
                      Consumer(
                        builder: (context, ref, child) {
                          return ref
                              .watch(moduloListProvider)
                              .when(
                                data: (data) => DropdownButtonFormField<int>(
                                  value: selectedModuloId,
                                  hint: const Text('Modulo *'),
                                  items: data
                                      .map(
                                        (i) => DropdownMenuItem(
                                          value: i.id,
                                          child: Text(i.denominazione),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      stfSetState(() => selectedModuloId = v),
                                  validator: (v) =>
                                      v == null ? 'Obbligatorio' : null,
                                ),
                                loading: () =>
                                    const CircularProgressIndicator(),
                                error: (e, s) => const Text('Errore'),
                              );
                        },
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
                        lezioneControllerProvider.notifier,
                      );
                      // Formatta le date nel formato ISO atteso dal backend
                      final dataISO = DateFormat(
                        'yyyy-MM-dd',
                      ).format(selectedDate!);
                      // Il backend si aspetta solo l'ora, non la data completa
                      final oraInizioPerBackend = '$oraInizioSelezionata:00';
                      final oraFinePerBackend = '$oraFineSelezionata:00';

                      if (isEditing) {
                        final dto = ModificaLezioneRequestDTO(
                          id: lezione.id,
                          data: dataISO,
                          oraInizio: oraInizioPerBackend,
                          oraFine: oraFinePerBackend,
                          descrizione: descrizioneController.text,
                          idCorso: selectedCorsoId!,
                          idDocente: selectedDocenteId!,
                          idModulo: selectedModuloId!,
                        );
                        notifier.updateLezione(dto);
                      } else {
                        final dto = AggiungiLezioneRequestDTO(
                          data: dataISO,
                          oraInizio: oraInizioPerBackend,
                          oraFine: oraFinePerBackend,
                          descrizione: descrizioneController.text,
                          idCorso: selectedCorsoId!,
                          idDocente: selectedDocenteId!,
                          idModulo: selectedModuloId!,
                        );
                        notifier.addLezione(dto);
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
