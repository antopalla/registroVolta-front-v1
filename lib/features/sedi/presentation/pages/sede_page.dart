import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/sede.dart';
import '../../providers/sede_controller.dart';

class SedePage extends ConsumerWidget {
  const SedePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sedeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Sedi'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(sedeControllerProvider.notifier).fetchSedi(),
        child: Center(
          child: switch (state) {
            SedeInitial() || SedeLoading() => const CircularProgressIndicator(),
            SedeError(message: final msg) => Text('Errore: $msg'),
            SedeLoaded(sedi: final sedi) =>
              sedi.isEmpty
                  ? const Text('Nessuna sede trovata. Aggiungine una nuova!')
                  : _buildSediTableLayout(sedi, context, ref),
            SedeState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditSedeDialog(context, ref),
        tooltip: 'Aggiungi Sede',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Costruisce un layout reattivo con stile coerente
  Widget _buildSediTableLayout(
    List<Sede> sedi,
    BuildContext context,
    WidgetRef ref,
  ) {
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
                      'Nome Sede',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Indirizzo',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Città',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'CAP',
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
                rows: sedi
                    .map(
                      (s) => DataRow(
                        cells: [
                          DataCell(Text(s.nome)),
                          DataCell(Text(s.indirizzo)),
                          DataCell(Text(s.citta)),
                          DataCell(Text(s.cap)),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showAddOrEditSedeDialog(
                                    context,
                                    ref,
                                    sede: s,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => ref
                                      .read(sedeControllerProvider.notifier)
                                      .deleteSede(s.id),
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
          return ListView.builder(
            itemCount: sedi.length,
            itemBuilder: (context, index) {
              final s = sedi[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    s.nome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${s.indirizzo}, ${s.citta}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () =>
                            _showAddOrEditSedeDialog(context, ref, sede: s),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(sedeControllerProvider.notifier)
                            .deleteSede(s.id),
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

  /// Mostra il dialogo per aggiungere o modificare una sede.
  void _showAddOrEditSedeDialog(
    BuildContext context,
    WidgetRef ref, {
    Sede? sede,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = sede != null;
    final nomeController = TextEditingController(text: sede?.nome ?? '');
    final indirizzoController = TextEditingController(
      text: sede?.indirizzo ?? '',
    );
    final cittaController = TextEditingController(text: sede?.citta ?? '');
    final capController = TextEditingController(text: sede?.cap ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifica Sede' : 'Aggiungi Sede'),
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
                    controller: indirizzoController,
                    decoration: const InputDecoration(labelText: 'Indirizzo *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: cittaController,
                    decoration: const InputDecoration(labelText: 'Città *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: capController,
                    decoration: const InputDecoration(labelText: 'CAP *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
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
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final notifier = ref.read(sedeControllerProvider.notifier);

                  if (isEditing) {
                    final dto = ModificaSedeRequestDTO(
                      id: sede.id,
                      nome: nomeController.text,
                      indirizzo: indirizzoController.text,
                      citta: cittaController.text,
                      cap: capController.text,
                    );
                    notifier.updateSede(dto);
                  } else {
                    final dto = AggiungiSedeRequestDTO(
                      nome: nomeController.text,
                      indirizzo: indirizzoController.text,
                      citta: cittaController.text,
                      cap: capController.text,
                    );
                    notifier.addSede(dto);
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
  }
}
