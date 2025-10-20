import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/lezione.dart';
import '../../../../core/models/studente.dart';
import '../../../assenze/providers/assenza_controller.dart';
import '../../../studenti/providers/studenti_controller.dart';
import 'aggiungi_assenza_dialog.dart';
import 'modifica_assenza_dialog.dart';

class AppelloDialog extends ConsumerStatefulWidget {
  final Lezione lezione;
  const AppelloDialog({super.key, required this.lezione});

  @override
  ConsumerState<AppelloDialog> createState() => _AppelloDialogState();
}

class _AppelloDialogState extends ConsumerState<AppelloDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Appello - ${widget.lezione.descrizione}'),
      // Usiamo contentPadding a zero per far sì che il TabBar si estenda fino ai bordi
      contentPadding: const EdgeInsets.all(0),
      content: SizedBox(
        width: 500,
        height: 400,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Presenti'),
                  Tab(text: 'Assenti'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildListaPresenti(), _buildListaAssenti()],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Chiudi'),
        ),
      ],
    );
  }

  /// Costruisce la tab con la lista degli studenti non ancora segnati come assenti.
  Widget _buildListaPresenti() {
    final studentiAsync = ref.watch(
      studentiByCorsoProvider(widget.lezione.idCorso),
    );
    final assentiAsync = ref.watch(assenzeByLezioneProvider(widget.lezione.id));

    // Combiniamo i due provider per calcolare chi è presente
    return assentiAsync.when(
      data: (assenti) {
        return studentiAsync.when(
          data: (studenti) {
            final idsAssenti = assenti.map((a) => a.idStudente).toSet();
            final studentiPresenti = studenti
                .where((s) => !idsAssenti.contains(s.id))
                .toList();
            if (studentiPresenti.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Tutti gli studenti sono stati registrati come assenti.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return ListView.builder(
              itemCount: studentiPresenti.length,
              itemBuilder: (context, index) {
                final studente = studentiPresenti[index];
                return ListTile(
                  title: Text('${studente.nome} ${studente.cognome}'),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withOpacity(0.1),
                      foregroundColor: Colors.redAccent,
                    ),
                    onPressed: () => showDialog(
                      context: context,
                      // Passa il context del dialogo principale per la SnackBar
                      builder: (dialogContext) => AggiungiAssenzaDialog(
                        studente: studente,
                        lezione: widget.lezione,
                        mainContext: context,
                      ),
                    ),
                    child: const Text('Segna Assenza'),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => const Center(
            child: Text('Errore nel caricamento degli studenti.'),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) =>
          const Center(child: Text('Errore nel caricamento delle assenze.')),
    );
  }

  /// Costruisce la tab con le assenze già registrate.
  Widget _buildListaAssenti() {
    final assentiAsync = ref.watch(assenzeByLezioneProvider(widget.lezione.id));
    final studentiAsync = ref.watch(
      studentiByCorsoProvider(widget.lezione.idCorso),
    );

    return assentiAsync.when(
      data: (assenti) {
        if (assenti.isEmpty) {
          return const Center(
            child: Text('Nessuna assenza registrata per questa lezione.'),
          );
        }
        return ListView.builder(
          itemCount: assenti.length,
          itemBuilder: (context, index) {
            final assenza = assenti[index];
            final studente = studentiAsync.asData?.value.firstWhere(
              (s) => s.id == assenza.idStudente,
              orElse: () => Studente(
                id: 0,
                nome: 'Studente',
                cognome: 'Rimosso',
                username: '',
                ruolo: '',
              ),
            );

            String formatDurata(double durata) {
              final ore = durata.floor();
              final minuti = ((durata - ore) * 60).round();
              return (ore > 0 ? '${ore}h ' : '') +
                  (minuti > 0 ? '${minuti}m' : '');
            }

            return ListTile(
              title: Text('${studente?.nome} ${studente?.cognome}'),
              subtitle: Text('Durata: ${formatDurata(assenza.durata)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                    tooltip: 'Modifica Durata',
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => ModificaAssenzaDialog(
                        assenza: assenza,
                        lezione: widget.lezione,
                        mainContext: context,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Rimuovi Assenza',
                    onPressed: () => ref
                        .read(assenzaControllerProvider.notifier)
                        .deleteAssenzaByLezione(assenza.id, widget.lezione.id),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) =>
          const Center(child: Text('Errore nel caricamento delle assenze.')),
    );
  }
}
