import 'package:flutter/material.dart';

class BachecaPage extends StatelessWidget {
  const BachecaPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Lista di dati fittizi per la bacheca
    final List<Map<String, String>> avvisi = [
      {
        'titolo': 'Chiusura Scuola per Festività',
        'data': '22 Settembre 2025',
        'contenuto':
            'Si comunica che, in occasione delle festività patronali, la scuola rimarrà chiusa nei giorni 25 e 26 Settembre. Le lezioni riprenderanno regolarmente Lunedì 29.',
      },
      {
        'titolo': 'Convocazione Consiglio di Classe',
        'data': '20 Settembre 2025',
        'contenuto':
            'I docenti del corso di Informatica sono convocati per il giorno 30 Settembre alle ore 15:30 per discutere l\'andamento didattico del primo bimestre.',
      },
      {
        'titolo': 'Inizio Progetto "Green School"',
        'data': '18 Settembre 2025',
        'contenuto':
            'A partire da Ottobre, prenderà il via il progetto "Green School" per la sensibilizzazione sulla raccolta differenziata. Maggiori dettagli verranno forniti a breve.',
      },
      {
        'titolo': 'Scadenza Iscrizioni Corsi Pomeridiani',
        'data': '15 Settembre 2025',
        'contenuto':
            'Si ricorda a tutti gli studenti che il termine ultimo per l\'iscrizione ai corsi pomeridiani di lingua e sport è fissato per il giorno 28 Settembre.',
      },
    ];

    return Scaffold(
      // Non usiamo un AppBar qui, perché è gestita dal layout principale
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titolo della pagina
            Text(
              'Bacheca Annunci',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Lista degli avvisi
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                itemCount: avvisi.length,
                itemBuilder: (context, index) {
                  final avviso = avvisi[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            avviso['titolo']!,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pubblicato il: ${avviso['data']}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey.shade600),
                          ),
                          const Divider(height: 24),
                          Text(
                            avviso['contenuto']!,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  height: 1.5, // Migliora la leggibilità
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
