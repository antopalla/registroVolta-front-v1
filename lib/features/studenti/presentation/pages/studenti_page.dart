import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import '../../../../core/models/studente.dart';
import '../../../corsi/providers/corsi_controller.dart';
import '../../providers/studenti_controller.dart';

class StudentiPage extends ConsumerWidget {
  const StudentiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studentiControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestione Studenti'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(studentiControllerProvider.notifier).fetchStudenti(),
        child: Center(
          child: switch (state) {
            StudentiInitial() ||
            StudentiLoading() => const CircularProgressIndicator(),
            StudentiError(message: final msg) => Text('Errore: $msg'),
            StudentiLoaded(studenti: final studenti) =>
              studenti.isEmpty
                  ? const Text(
                      'Nessuno studente trovato. Aggiungine uno nuovo!',
                    )
                  : _buildStudentiTableLayout(studenti, context, ref),
            StudentiState() => throw UnimplementedError(),
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditStudenteDialog(context, ref),
        tooltip: 'Aggiungi Studente',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStudentiTableLayout(
    List<Studente> studenti,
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
                rows: studenti
                    .map(
                      (studente) => DataRow(
                        cells: [
                          DataCell(
                            Text('${studente.nome} ${studente.cognome}'),
                          ),
                          DataCell(Text(studente.username)),
                          DataCell(Text(studente.codiceFiscale ?? 'N/A')),
                          DataCell(
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _showAddOrEditStudenteDialog(
                                    context,
                                    ref,
                                    studente: studente,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => ref
                                      .read(studentiControllerProvider.notifier)
                                      .eliminaStudente(studente.id),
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
            itemCount: studenti.length,
            itemBuilder: (context, index) {
              final studente = studenti[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Text(
                    '${studente.nome} ${studente.cognome}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(studente.username),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blue,
                        ),
                        onPressed: () => _showAddOrEditStudenteDialog(
                          context,
                          ref,
                          studente: studente,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => ref
                            .read(studentiControllerProvider.notifier)
                            .eliminaStudente(studente.id),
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
  void _showAddOrEditStudenteDialog(
    BuildContext context,
    WidgetRef ref, {
    Studente? studente,
  }) {
    final formKey = GlobalKey<FormState>();
    final isEditing = studente != null;

    final nomeController = TextEditingController(text: studente?.nome ?? '');
    final cognomeController = TextEditingController(
      text: studente?.cognome ?? '',
    );
    final cfController = TextEditingController(
      text: studente?.codiceFiscale ?? '',
    );
    final idDiarioController = TextEditingController(
      text: studente?.idDiario?.toString() ?? '',
    );

    // Stato locale per la data, separato dal controller di testo
    DateTime? selectedDate = studente?.dataNascita != null
        ? DateTime.parse(studente!.dataNascita!)
        : null;
    final dataNascitaController = TextEditingController(
      text: selectedDate != null
          ? DateFormat('dd/MM/yyyy').format(selectedDate)
          : '',
    );
    int? selectedCorsoId = studente?.idCorso;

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
              title: Text(
                isEditing ? 'Modifica Studente' : 'Aggiungi Studente',
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isEditing) ...[
                        TextFormField(
                          initialValue: studente.username,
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
                            v!.trim().isEmpty ? 'Il nome è obbligatorio' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: cognomeController,
                        decoration: const InputDecoration(
                          labelText: 'Cognome *',
                        ),
                        validator: (v) => v!.trim().isEmpty
                            ? 'Il cognome è obbligatorio'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: cfController,
                        decoration: const InputDecoration(
                          labelText: 'Codice Fiscale *',
                        ),
                        validator: (v) => v!.trim().isEmpty
                            ? 'Il codice fiscale è obbligatorio'
                            : null,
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
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: idDiarioController,
                        decoration: const InputDecoration(
                          labelText: 'ID Diario',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      Consumer(
                        builder: (context, ref, child) {
                          final corsiAsync = ref.watch(corsiListProvider);
                          return corsiAsync.when(
                            data: (corsi) => DropdownButtonFormField<int>(
                              value: selectedCorsoId,
                              isExpanded: true,
                              hint: const Text('Seleziona corso'),
                              items: corsi
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(
                                        c.nome,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  stfSetState(() => selectedCorsoId = value),
                              decoration: const InputDecoration(
                                labelText: 'Corso',
                              ),
                            ),
                            loading: () => const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            error: (err, stack) =>
                                const Text('Errore nel caricamento dei corsi'),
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
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final notifier = ref.read(
                        studentiControllerProvider.notifier,
                      );

                      // Prepara la data per l'API nel formato corretto
                      final dataNascitaAPI = selectedDate != null
                          ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                          : null;

                      if (isEditing) {
                        final dto = ModificaStudenteRequestDTO(
                          id: studente.id,
                          nome: nomeController.text,
                          cognome: cognomeController.text,
                          codiceFiscale: cfController.text,
                          dataNascita: dataNascitaAPI,
                          idCorso: selectedCorsoId,
                          idDiario: idDiarioController.text.isNotEmpty
                              ? int.tryParse(idDiarioController.text)
                              : null,
                        );
                        notifier.modificaStudente(dto);
                      } else {
                        final dto = AggiungiStudenteRequestDTO(
                          nome: nomeController.text,
                          cognome: cognomeController.text,
                          codiceFiscale: cfController.text,
                          dataNascita: dataNascitaAPI,
                          idCorso: selectedCorsoId,
                          idDiario: idDiarioController.text.isNotEmpty
                              ? int.tryParse(idDiarioController.text)
                              : null,
                        );
                        final credentials = await notifier.addStudente(dto);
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

  // Dialogo per mostrare le credenziali dopo l'aggiunta
  void _showCredentialsDialog(
    BuildContext context,
    UsernamePasswordResponseDTO credentials,
  ) {
    final credentialsText =
        'Username: ${credentials.username}\nPassword: ${credentials.plainPassword}';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Studente Aggiunto con Successo!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
            // NUOVO PULSANTE PER IL DOWNLOAD
            TextButton(
              child: const Text('Scarica (.txt)'),
              onPressed: () {
                // 1. Prepara il contenuto del file
                final bytes = utf8.encode(credentialsText);
                final blob = html.Blob([bytes]);
                final url = html.Url.createObjectUrlFromBlob(blob);

                // 2. Crea un link "invisibile" e lo clicca per avviare il download
                final anchor = html.AnchorElement(href: url)
                  ..setAttribute(
                    "download",
                    "credenziali_${credentials.username}.txt",
                  )
                  ..click();

                // 3. Pulisce l'URL temporaneo creato
                html.Url.revokeObjectUrl(url);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Download avviato...')),
                );
              },
            ),
            TextButton(
              child: const Text('Copia Credenziali'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: credentialsText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Credenziali copiate negli appunti!'),
                  ),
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
