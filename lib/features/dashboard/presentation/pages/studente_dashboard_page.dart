import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/token_provider.dart';

class StudenteDashboardPage extends ConsumerWidget {
  const StudenteDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Recuperiamo il nome dell'utente dal token per un saluto personalizzato
    final tokenAsync = ref.watch(decodedTokenProvider);
    final nomeUtente =
        tokenAsync.asData?.value['nomecognome']?.toString().split(' ').first ??
        'Studente';

    // Lista di card fittizie per la dashboard
    final List<Map<String, dynamic>> dashboardItems = [
      {
        'icon': Icons.person_off_outlined,
        'label': 'Le mie Assenze',
        'color': Colors.orange.shade700,
      },
      {
        'icon': Icons.star_border_outlined,
        'label': 'I miei Voti',
        'color': Colors.blue.shade700,
      },
      {
        'icon': Icons.calendar_today_outlined,
        'label': 'Orario Lezioni',
        'color': Colors.green.shade700,
      },
      {
        'icon': Icons.folder_open_outlined,
        'label': 'Materiale Didattico',
        'color': Colors.purple.shade700,
      },
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Messaggio di benvenuto
            Text(
              'Ciao, $nomeUtente!',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Benvenuto nella tua area personale.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),

            // Griglia con le funzionalità
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                itemCount: dashboardItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (context, index) {
                  final item = dashboardItems[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        // TODO: Aggiungere la navigazione alla pagina corrispondente
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Navigazione per "${item['label']}" non ancora implementata.',
                            ),
                          ),
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item['icon'], size: 40, color: item['color']),
                          const SizedBox(height: 16),
                          Text(
                            item['label'],
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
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
