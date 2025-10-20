import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/token_provider.dart';
import '../../../corsi/providers/corsi_controller.dart';
import '../widgets/aggiungi_lezione_dialog.dart';
import '../widgets/appello_dialog.dart';
import '../../providers/registro_controller.dart';

class RegistroGiornalieroPage extends ConsumerStatefulWidget {
  const RegistroGiornalieroPage({super.key});
  @override
  ConsumerState<RegistroGiornalieroPage> createState() =>
      _RegistroGiornalieroPageState();
}

class _RegistroGiornalieroPageState
    extends ConsumerState<RegistroGiornalieroPage> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedCorsoId;

  @override
  void initState() {
    super.initState();
    Intl.defaultLocale = 'it_IT';
  }

  void _fetchLezioni() {
    if (_selectedCorsoId != null) {
      ref
          .read(registroControllerProvider.notifier)
          .getLezioni(_selectedCorsoId!, _selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final registroState = ref.watch(registroControllerProvider);
    final corsiAsync = ref.watch(corsiListProvider);
    final ruolo = ref.watch(decodedTokenProvider).asData?.value['ruolo'] ?? '';

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // === LA CORREZIONE È QUI: Filtri reattivi ===
            LayoutBuilder(
              builder: (context, constraints) {
                // Se lo schermo è stretto, usa una Column
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      _buildDatePicker(),
                      const SizedBox(height: 16),
                      _buildCorsoDropdown(corsiAsync),
                    ],
                  );
                }
                // Altrimenti, usa una Row
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildDatePicker()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildCorsoDropdown(corsiAsync)),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            // Lista delle lezioni
            Expanded(
              child: registroState.lezioni.when(
                data: (lezioni) => lezioni.isEmpty
                    ? const Center(
                        child: Text(
                          'Nessuna lezione trovata per questa selezione.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: lezioni.length,
                        itemBuilder: (context, index) {
                          final lezione = lezioni[index];

                          String oraInizioFormatted = 'Err';
                          String oraFineFormatted = 'Err';
                          try {
                            final dataBase = lezione.data.split('T')[0];
                            oraInizioFormatted = DateFormat('HH:mm').format(
                              DateTime.parse('$dataBase ${lezione.oraInizio}'),
                            );
                            oraFineFormatted = DateFormat('HH:mm').format(
                              DateTime.parse('$dataBase ${lezione.oraFine}'),
                            );
                          } catch (e) {
                            print(
                              "Errore nel parsing dell'orario della lezione: $e",
                            );
                          }

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.class_outlined),
                              title: Text(
                                lezione.descrizione,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                'Ore: $oraInizioFormatted - $oraFineFormatted',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.playlist_add_check,
                                  color: Colors.teal,
                                ),
                                tooltip: 'Fai l\'appello',
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) =>
                                      AppelloDialog(lezione: lezione),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => const Center(
                  child: Text('Errore nel caricamento delle lezioni'),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          (ruolo == 'TUTOR' || ruolo == 'DOCENTE') && _selectedCorsoId != null
          ? FloatingActionButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AggiungiLezioneDialog(
                    dataSelezionata: _selectedDate,
                    corsoSelezionatoId: _selectedCorsoId!,
                  ),
                );
              },
              child: const Icon(Icons.add),
              tooltip: 'Aggiungi Lezione',
            )
          : null,
    );
  }

  // Widget helper per il DatePicker
  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          locale: const Locale('it', 'IT'),
        );
        if (picked != null) {
          setState(() => _selectedDate = picked);
          _fetchLezioni();
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Giorno',
          border: OutlineInputBorder(),
        ),
        child: Text(DateFormat('EEEE, d MMMM y').format(_selectedDate)),
      ),
    );
  }

  // Widget helper per il Dropdown dei corsi
  Widget _buildCorsoDropdown(AsyncValue<List<dynamic>> corsiAsync) {
    return corsiAsync.when(
      data: (corsi) => DropdownButtonFormField<int>(
        value: _selectedCorsoId,
        hint: const Text('Seleziona un corso'),
        decoration: const InputDecoration(
          labelText: 'Corso',
          border: OutlineInputBorder(),
        ),
        items: corsi
            .map(
              (c) => DropdownMenuItem(
                value: c.id as int,
                child: Text(c.nome, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: (val) {
          setState(() => _selectedCorsoId = val);
          _fetchLezioni();
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => const InputDecorator(
        decoration: InputDecoration(
          labelText: 'Corso',
          border: OutlineInputBorder(),
          errorText: 'Errore',
        ),
        child: Text(''),
      ),
    );
  }
}
