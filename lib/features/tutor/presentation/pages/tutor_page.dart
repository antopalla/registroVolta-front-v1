import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'package:flutter/services.dart';
import '../../../../core/models/studente.dart'; // Per UsernamePasswordResponseDTO
import '../../../../core/models/tutor.dart';
import '../../providers/tutor_controller.dart';

class TutorPage extends ConsumerWidget {
  const TutorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tutorControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Tutor'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(tutorControllerProvider.notifier).fetchTutor(),
        child: Center(
          child: switch (state) {
            TutorInitial() ||
            TutorLoading() => const CircularProgressIndicator(),
            TutorError(message: final msg) => Text('Errore: $msg'),
            TutorLoaded(tutor: final tutor) =>
              tutor.isEmpty
                  ? const Text('Nessun tutor trovato. Aggiungine uno nuovo!')
                  : _buildTutorTableLayout(tutor, context, ref),
            TutorState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditTutorDialog(context, ref),
        tooltip: 'Aggiungi Tutor',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTutorTableLayout(
    List<Tutor> tutor,
    BuildContext context,
    WidgetRef ref,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 700;
        if (isDesktop) {
          return SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Nome e Cognome')),
                DataColumn(label: Text('Username')),
                DataColumn(label: Text('Codice Fiscale')),
                DataColumn(label: Text('Azioni')),
              ],
              rows: tutor
                  .map(
                    (t) => DataRow(
                      cells: [
                        DataCell(Text('${t.nome} ${t.cognome}')),
                        DataCell(Text(t.username)),
                        DataCell(Text(t.codiceFiscale ?? 'N/A')),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _showAddOrEditTutorDialog(
                                  context,
                                  ref,
                                  tutor: t,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => ref
                                    .read(tutorControllerProvider.notifier)
                                    .deleteTutor(t.id),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          );
        } else {
          return ListView.builder(
            itemCount: tutor.length,
            itemBuilder: (context, index) {
              final t = tutor[index];
              return Card(
                child: ListTile(
                  title: Text('${t.nome} ${t.cognome}'),
                  subtitle: Text(t.username),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            _showAddOrEditTutorDialog(context, ref, tutor: t),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(tutorControllerProvider.notifier)
                            .deleteTutor(t.id),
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

  void _showAddOrEditTutorDialog(
    BuildContext context,
    WidgetRef ref, {
    Tutor? tutor,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = tutor != null;
    final nomeController = TextEditingController(text: tutor?.nome ?? '');
    final cognomeController = TextEditingController(text: tutor?.cognome ?? '');
    final cfController = TextEditingController(
      text: tutor?.codiceFiscale ?? '',
    );
    final dataNascitaController = TextEditingController(
      text: tutor?.dataNascita ?? '',
    );

    Future<void> selectDate(BuildContext dialogContext) async {
      final DateTime? picked = await showDatePicker(
        context: dialogContext,
        initialDate: DateTime.now(),
        firstDate: DateTime(1950),
        lastDate: DateTime.now(),
      );
      if (picked != null) {
        dataNascitaController.text = DateFormat('yyyy-MM-dd').format(picked);
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Modifica Tutor' : 'Aggiungi Tutor'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isEditing) ...[
                    TextFormField(
                      initialValue: tutor.username,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: 'Username'),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: cognomeController,
                    decoration: const InputDecoration(labelText: 'Cognome *'),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: cfController,
                    decoration: const InputDecoration(
                      labelText: 'Codice Fiscale *',
                    ),
                    validator: (v) => v!.trim().isEmpty ? 'Obbligatorio' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: dataNascitaController,
                    decoration: InputDecoration(
                      labelText: 'Data di Nascita',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => selectDate(dialogContext),
                      ),
                    ),
                    readOnly: true,
                    onTap: () => selectDate(dialogContext),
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
                  final notifier = ref.read(tutorControllerProvider.notifier);
                  Navigator.of(dialogContext).pop();
                  if (isEditing) {
                    final dto = ModificaTutorRequestDTO(
                      id: tutor.id,
                      nome: nomeController.text,
                      cognome: cognomeController.text,
                      codiceFiscale: cfController.text,
                      dataNascita: dataNascitaController.text.isNotEmpty
                          ? dataNascitaController.text
                          : null,
                    );
                    await notifier.updateTutor(dto);
                  } else {
                    final dto = AggiungiTutorRequestDTO(
                      nome: nomeController.text,
                      cognome: cognomeController.text,
                      codiceFiscale: cfController.text,
                      dataNascita: dataNascitaController.text.isNotEmpty
                          ? dataNascitaController.text
                          : null,
                    );
                    final credentials = await notifier.addTutor(dto);
                    if (credentials != null && context.mounted) {
                      _showCredentialsDialog(context, credentials);
                    }
                  }
                }
              },
              child: const Text('Salva'),
            ),
          ],
        );
      },
    );
  }

  void _showCredentialsDialog(
    BuildContext context,
    UsernamePasswordResponseDTO credentials,
  ) {
    final credentialsText =
        'Username: ${credentials.username}\nPassword: ${credentials.plainPassword}';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tutor Aggiunto con Successo!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Salvare e comunicare le seguenti credenziali:'),
              const SizedBox(height: 16),
              SelectableText(
                credentialsText,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Scarica (.txt)'),
              onPressed: () {
                final bytes = utf8.encode(credentialsText);
                final blob = html.Blob([bytes]);
                final url = html.Url.createObjectUrlFromBlob(blob);
                final anchor = html.AnchorElement(href: url)
                  ..setAttribute(
                    "download",
                    "credenziali_${credentials.username}.txt",
                  )
                  ..click();
                html.Url.revokeObjectUrl(url);
              },
            ),
            TextButton(
              child: const Text('Copia'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: credentialsText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Credenziali copiate!')),
                );
              },
            ),
            ElevatedButton(
              child: const Text('OK'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
}
