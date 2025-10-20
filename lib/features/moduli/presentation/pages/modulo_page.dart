import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/corso.dart';
import '../../../../core/models/modulo.dart';
import '../../../../core/models/docente.dart';
import '../../../corsi/providers/corsi_controller.dart';
import '../../../docenti/providers/docente_controller.dart';
import '../../providers/modulo_controller.dart';

class ModuloPage extends ConsumerWidget {
  const ModuloPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(moduloControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Moduli'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(moduloControllerProvider.notifier).fetchModuli(),
        child: Center(
          child: switch (state) {
            ModuloInitial() ||
            ModuloLoading() => const CircularProgressIndicator(),
            ModuloError(message: final msg) => Text('Errore: $msg'),
            ModuloLoaded(moduli: final moduli) =>
              moduli.isEmpty
                  ? const Text('Nessun modulo trovato. Aggiungine uno nuovo!')
                  : _buildModuliTableLayout(moduli, context, ref),
            ModuloState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditModuloDialog(context, ref),
        tooltip: 'Aggiungi Modulo',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Costruisce un layout reattivo con stile coerente
  Widget _buildModuliTableLayout(
    List<Modulo> moduli,
    BuildContext context,
    WidgetRef ref,
  ) {
    final corsiList = ref.watch(corsiListProvider);
    final docentiList = ref.watch(docenteListProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 700;
        if (isDesktop) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 24,
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'Denominazione',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Corso di Appartenenza',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Docente',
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
                rows: moduli.map((modulo) {
                  final corsoNome = corsiList.asData?.value
                      .firstWhere(
                        (c) => c.id == modulo.idCorso,
                        orElse: () => Corso(
                          id: 0,
                          nome: 'N/A',
                          descrizione: '',
                          idSede: 0,
                          idTutor: 0,
                        ),
                      )
                      .nome;
                  final docente = docentiList.asData?.value.firstWhere(
                    (t) => t.id == modulo.idDocente,
                    orElse: () =>
                        Docente(id: 0, nome: 'N/A', cognome: '', username: ''),
                  );
                  final docenteNomeCompleto = (docente != null)
                      ? '${docente.nome} ${docente.cognome}'
                      : 'N/A';

                  return DataRow(
                    cells: [
                      DataCell(Text(modulo.denominazione)),
                      DataCell(Text(corsoNome ?? '...')),
                      DataCell(Text(docenteNomeCompleto)),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.blue,
                              ),
                              onPressed: () => _showAddOrEditModuloDialog(
                                context,
                                ref,
                                modulo: modulo,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => ref
                                  .read(moduloControllerProvider.notifier)
                                  .deleteModulo(modulo.id),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        } else {
          return ListView.builder(
            itemCount: moduli.length,
            itemBuilder: (context, index) {
              final modulo = moduli[index];
              final corsoNome = corsiList.asData?.value
                  .firstWhere(
                    (c) => c.id == modulo.idCorso,
                    orElse: () => Corso(
                      id: 0,
                      nome: 'N/A',
                      descrizione: '',
                      idSede: 0,
                      idTutor: 0,
                    ),
                  )
                  .nome;
              final docente = docentiList.asData?.value.firstWhere(
                (t) => t.id == modulo.idDocente,
                orElse: () =>
                    Docente(id: 0, nome: 'N/A', cognome: '', username: ''),
              );
              final docenteNomeCompleto = (docente != null)
                  ? '${docente.nome} ${docente.cognome}'
                  : 'N/A';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    modulo.denominazione,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Corso: ${corsoNome ?? '...'} | Docente: $docenteNomeCompleto',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditModuloDialog(
                          context,
                          ref,
                          modulo: modulo,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(moduloControllerProvider.notifier)
                            .deleteModulo(modulo.id),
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

  void _showAddOrEditModuloDialog(
    BuildContext context,
    WidgetRef ref, {
    Modulo? modulo,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = modulo != null;
    final denominazioneController = TextEditingController(
      text: modulo?.denominazione ?? '',
    );
    int? selectedCorsoId = modulo?.idCorso;
    int? selectedDocenteId = modulo?.idDocente;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifica Modulo' : 'Aggiungi Modulo'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: denominazioneController,
                    decoration: const InputDecoration(
                      labelText: 'Denominazione *',
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (context, ref, child) {
                      return ref
                          .watch(corsiListProvider)
                          .when(
                            data: (corsi) => DropdownButtonFormField<int>(
                              value: selectedCorsoId,
                              hint: const Text('Seleziona un corso'),
                              items: corsi
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(c.nome),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => selectedCorsoId = v,
                              validator: (v) =>
                                  v == null ? 'Obbligatorio' : null,
                              decoration: const InputDecoration(
                                labelText: 'Corso *',
                              ),
                            ),
                            loading: () => const CircularProgressIndicator(),
                            error: (e, s) => const Text('Errore corsi'),
                          );
                    },
                  ),
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (context, ref, child) {
                      return ref
                          .watch(docenteListProvider)
                          .when(
                            data: (docenti) => DropdownButtonFormField<int>(
                              value: selectedDocenteId,
                              hint: const Text('Seleziona un docente'),
                              items: docenti
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t.id,
                                      child: Text('${t.nome} ${t.cognome}'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => selectedDocenteId = v,
                              validator: (v) =>
                                  v == null ? 'Obbligatorio' : null,
                              decoration: const InputDecoration(
                                labelText: 'Docente *',
                              ),
                            ),
                            loading: () => const CircularProgressIndicator(),
                            error: (e, s) => const Text('Errore docenti'),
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
                  final notifier = ref.read(moduloControllerProvider.notifier);
                  if (isEditing) {
                    final dto = ModificaModuloRequestDTO(
                      id: modulo.id,
                      denominazione: denominazioneController.text,
                      idCorso: selectedCorsoId!,
                      idDocente: selectedDocenteId!,
                    );
                    notifier.updateModulo(dto);
                  } else {
                    final dto = AggiungiModuloRequestDTO(
                      denominazione: denominazioneController.text,
                      idCorso: selectedCorsoId!,
                      idDocente: selectedDocenteId!,
                    );
                    notifier.addModulo(dto);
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
