import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/corso.dart';
import '../../../sedi/providers/sede_controller.dart';
import '../../../tutor/providers/tutor_controller.dart';
import '../../providers/corsi_controller.dart';

class CorsiPage extends ConsumerWidget {
  const CorsiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(corsiControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Corsi'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(corsiControllerProvider.notifier).fetchCorsi(),
        child: Center(
          child: switch (state) {
            CorsiInitial() ||
            CorsiLoading() => const CircularProgressIndicator(),
            CorsiError(message: final msg) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Errore: $msg', textAlign: TextAlign.center),
            ),
            CorsiLoaded(corsi: final corsi) =>
              corsi.isEmpty
                  ? const Text('Nessun corso trovato. Aggiungine uno nuovo!')
                  : _buildCorsiTableLayout(corsi, context, ref),
            // TODO: Handle this case.
            CorsiState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditCorsoDialog(context, ref),
        tooltip: 'Aggiungi Corso',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Costruisce un layout reattivo: DataTable per desktop, ListView per mobile.
  Widget _buildCorsiTableLayout(
    List<Corso> corsi,
    BuildContext context,
    WidgetRef ref,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 700;

        if (isDesktop) {
          // VISTA DESKTOP: DataTable
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 24,
                headingRowColor: WidgetStateProperty.all(
                  Color.fromARGB(20, 0, 0, 0),
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'Nome Corso',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Descrizione',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Azioni',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: corsi
                    .map(
                      (corso) => DataRow(
                        cells: [
                          DataCell(Text(corso.nome)),
                          DataCell(
                            SizedBox(
                              width: 300,
                              child: Text(
                                corso.descrizione,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showAddOrEditCorsoDialog(
                                    context,
                                    ref,
                                    corso: corso,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => ref
                                      .read(corsiControllerProvider.notifier)
                                      .deleteCorso(corso.id),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        } else {
          // VISTA MOBILE: ListView di ListTile
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemCount: corsi.length,
            itemBuilder: (context, index) {
              final corso = corsi[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    corso.nome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    corso.descrizione,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditCorsoDialog(
                          context,
                          ref,
                          corso: corso,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(corsiControllerProvider.notifier)
                            .deleteCorso(corso.id),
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

  /// === IL DIALOGO È STATO COMPLETAMENTE AGGIORNATO ===
  void _showAddOrEditCorsoDialog(
    BuildContext context,
    WidgetRef ref, {
    Corso? corso,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = corso != null;

    final nomeController = TextEditingController(text: corso?.nome ?? '');
    final descrizioneController = TextEditingController(
      text: corso?.descrizione ?? '',
    );

    // Variabili per tenere traccia degli ID selezionati nei dropdown
    int? selectedSedeId = corso?.idSede;
    int? selectedTutorId = corso?.idTutor;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifica Corso' : 'Aggiungi Corso'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descrizioneController,
                    decoration: const InputDecoration(
                      labelText: 'Descrizione *',
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),

                  // --- Dropdown per le Sedi ---
                  Consumer(
                    builder: (context, ref, child) {
                      final sediAsync = ref.watch(sedeListProvider);
                      return sediAsync.when(
                        data: (sedi) => DropdownButtonFormField<int>(
                          value: selectedSedeId,
                          isExpanded: true,
                          hint: const Text('Seleziona una sede'),
                          items: sedi
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(s.nome),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => selectedSedeId = value,
                          validator: (value) =>
                              value == null ? 'Campo obbligatorio' : null,
                          decoration: const InputDecoration(
                            labelText: 'Sede *',
                          ),
                        ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, s) =>
                            const Text('Errore nel caricamento delle sedi'),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Dropdown per i Tutor ---
                  Consumer(
                    builder: (context, ref, child) {
                      final tutorAsync = ref.watch(tutorListProvider);
                      return tutorAsync.when(
                        data: (tutor) => DropdownButtonFormField<int>(
                          value: selectedTutorId,
                          isExpanded: true,
                          hint: const Text('Seleziona un tutor'),
                          items: tutor
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text('${t.nome} ${t.cognome}'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => selectedTutorId = value,
                          validator: (value) =>
                              value == null ? 'Campo obbligatorio' : null,
                          decoration: const InputDecoration(
                            labelText: 'Tutor *',
                          ),
                        ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, s) =>
                            const Text('Errore nel caricamento dei tutor'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annulla'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final notifier = ref.read(corsiControllerProvider.notifier);
                  if (isEditing) {
                    // Crea il DTO con gli ID selezionati
                    final dto = ModificaCorsoRequestDTO(
                      id: corso.id,
                      nome: nomeController.text,
                      descrizione: descrizioneController.text,
                      idSede: selectedSedeId!,
                      idTutor: selectedTutorId!,
                    );
                    notifier.updateCorso(dto);
                  } else {
                    // Crea il DTO con gli ID selezionati
                    final dto = AggiungiCorsoRequestDTO(
                      nome: nomeController.text,
                      descrizione: descrizioneController.text,
                      idSede: selectedSedeId!,
                      idTutor: selectedTutorId!,
                    );
                    notifier.addCorso(dto);
                  }
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Salva'),
            ),
          ],
        );
      },
    );
  }
}
