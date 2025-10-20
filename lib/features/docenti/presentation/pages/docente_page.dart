import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'package:flutter/services.dart';
import '../../../../core/models/docente.dart';
import '../../../../core/models/studente.dart'; // Per UsernamePasswordResponseDTO
import '../../providers/docente_controller.dart';

class DocentePage extends ConsumerWidget {
  const DocentePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(docenteControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Docenti'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(docenteControllerProvider.notifier).fetchDocenti(),
        child: Center(
          child: switch (state) {
            DocenteInitial() ||
            DocenteLoading() => const CircularProgressIndicator(),
            DocenteError(message: final msg) => Text('Errore: $msg'),
            DocenteLoaded(docenti: final docenti) =>
              docenti.isEmpty
                  ? const Text('Nessun docente trovato. Aggiungine uno nuovo!')
                  : _buildDocenteTableLayout(docenti, context, ref),
            DocenteState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditDocenteDialog(context, ref),
        tooltip: 'Aggiungi Docente',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Costruisce un layout reattivo: DataTable per desktop, ListView per mobile.
  Widget _buildDocenteTableLayout(
    List<Docente> docenti,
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
                      'Nome e Cognome',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Username',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Codice Fiscale',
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
                rows: docenti
                    .map(
                      (docente) => DataRow(
                        cells: [
                          DataCell(Text('${docente.nome} ${docente.cognome}')),
                          DataCell(Text(docente.username)),
                          DataCell(Text(docente.codiceFiscale ?? 'N/A')),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showAddOrEditDocenteDialog(
                                    context,
                                    ref,
                                    docente: docente,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => ref
                                      .read(docenteControllerProvider.notifier)
                                      .deleteDocente(docente.id),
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
            itemCount: docenti.length,
            itemBuilder: (context, index) {
              final docente = docenti[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    '${docente.nome} ${docente.cognome}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(docente.username),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditDocenteDialog(
                          context,
                          ref,
                          docente: docente,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(docenteControllerProvider.notifier)
                            .deleteDocente(docente.id),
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

  /// === IL DIALOGO È STATO AGGIORNATO CON LA CORRETTA GESTIONE DELLA DATA ===
  void _showAddOrEditDocenteDialog(
    BuildContext context,
    WidgetRef ref, {
    Docente? docente,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = docente != null;

    // Controller per i campi di testo
    final nomeController = TextEditingController(text: docente?.nome ?? '');
    final cognomeController = TextEditingController(
      text: docente?.cognome ?? '',
    );
    final cfController = TextEditingController(
      text: docente?.codiceFiscale ?? '',
    );

    // Stato locale per la data, separato dal controller di testo
    DateTime? selectedDate = docente?.dataNascita != null
        ? DateTime.parse(docente!.dataNascita!)
        : null;
    final dataNascitaController = TextEditingController(
      text: selectedDate != null
          ? DateFormat('dd/MM/yyyy').format(selectedDate)
          : '',
    );

    // Funzione helper per mostrare il DatePicker
    Future<void> _selectDate(
      BuildContext dialogContext,
      Function(VoidCallback) setStateFunc,
    ) async {
      final DateTime? picked = await showDatePicker(
        context: dialogContext,
        initialDate: selectedDate ?? DateTime.now(),
        firstDate: DateTime(1950),
        lastDate: DateTime.now(),
        locale: const Locale(
          'it',
          'IT',
        ), // Assicura che il calendario sia in italiano
      );
      if (picked != null && picked != selectedDate) {
        // Aggiorna lo stato locale del dialogo per riflettere la scelta
        setStateFunc(() {
          selectedDate = picked;
          // Formatta la data per la visualizzazione nel campo di testo
          dataNascitaController.text = DateFormat('dd/MM/yyyy').format(picked);
        });
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        // Usiamo StatefulBuilder per permettere al dialogo di aggiornare il suo stato interno
        return StatefulBuilder(
          builder: (stfContext, stfSetState) {
            return AlertDialog(
              title: Text(isEditing ? 'Modifica Docente' : 'Aggiungi Docente'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isEditing) ...[
                        TextFormField(
                          initialValue: docente.username,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: nomeController,
                        decoration: const InputDecoration(labelText: 'Nome *'),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: cognomeController,
                        decoration: const InputDecoration(
                          labelText: 'Cognome *',
                        ),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: cfController,
                        decoration: const InputDecoration(
                          labelText: 'Codice Fiscale *',
                        ),
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: dataNascitaController,
                        decoration: InputDecoration(
                          labelText: 'Data di Nascita',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () =>
                                _selectDate(dialogContext, stfSetState),
                          ),
                        ),
                        readOnly: true, // Impedisce la scrittura manuale
                        onTap: () => _selectDate(dialogContext, stfSetState),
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
                      final notifier = ref.read(
                        docenteControllerProvider.notifier,
                      );

                      // Prepara la data per l'API nel formato corretto
                      final dataNascitaAPI = selectedDate != null
                          ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                          : null;

                      if (isEditing) {
                        final dto = ModificaDocenteRequestDTO(
                          id: docente.id,
                          nome: nomeController.text,
                          cognome: cognomeController.text,
                          codiceFiscale: cfController.text,
                          dataNascita: dataNascitaAPI,
                        );
                        notifier.updateDocente(dto);
                      } else {
                        final dto = AggiungiDocenteRequestDTO(
                          nome: nomeController.text,
                          cognome: cognomeController.text,
                          codiceFiscale: cfController.text,
                          dataNascita: dataNascitaAPI,
                        );
                        final credentials = await notifier.addDocente(dto);
                        if (context.mounted && credentials != null) {
                          _showCredentialsDialog(context, credentials);
                        }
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

  /// Mostra il dialogo con le credenziali dopo l'aggiunta di un nuovo docente.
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
          title: const Text('Docente Aggiunto con Successo!'),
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
