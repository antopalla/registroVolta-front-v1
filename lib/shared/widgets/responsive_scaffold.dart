import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/token_provider.dart';
import '../../core/providers/view_mode_provider.dart';

class ResponsiveScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final List<NavigationRailDestination> destinations;

  const ResponsiveScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 768;

        if (isMobile) {
          // UI per Mobile (con Drawer)
          return Scaffold(
            appBar: AppBar(
              title: Text(title),
              actions: [_buildUserInfo(context, ref), _buildLogoutButton(ref)],
            ),
            drawer: Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                    ),
                    child: const Text(
                      'RegistroVolta',
                      style: TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ),
                  for (var i = 0; i < destinations.length; i++)
                    ListTile(
                      leading: destinations[i].icon,
                      title: (destinations[i].label as Text),
                      selected: selectedIndex == i,
                      onTap: () {
                        onDestinationSelected(i);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
            body: body,
          );
        } else {
          // UI per Desktop (con NavigationRail)
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  extended: true,
                  minExtendedWidth: 220,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Text(
                      'RegistroVolta',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  trailing: Padding(
                    padding: const EdgeInsets.only(bottom: 20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildUserInfo(context, ref),
                        const SizedBox(height: 8),
                        _buildLogoutButton(ref),
                      ],
                    ),
                  ),
                  destinations: destinations,
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildUserInfo(BuildContext context, WidgetRef ref) {
    final tokenAsync = ref.watch(decodedTokenProvider);

    return tokenAsync.when(
      data: (claims) {
        if (claims.isEmpty) return const SizedBox.shrink();
        final String displayName = claims['nomecognome'] ?? 'Utente';
        final String ruolo = claims['ruolo'] ?? 'N/D';

        return PopupMenuButton<String>(
          onSelected: (value) {
            final viewModeNotifier = ref.read(viewModeProvider.notifier);

            if (value == 'info') {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Informazioni Utente'),
                  content: SingleChildScrollView(
                    child: ListBody(
                      children: <Widget>[
                        Text('Nome e Cognome: $displayName'),
                        Text('Ruolo: $ruolo'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Chiudi'),
                    ),
                  ],
                ),
              );
            } else if (value == 'password') {
              context.go('/change-password');
            } else if (value == 'admin') {
              viewModeNotifier.state = ViewMode.admin;
            } else if (value == 'dashboard') {
              viewModeNotifier.state = ViewMode.dashboard;
            }
          },
          itemBuilder: (BuildContext context) {
            final currentMode = ref.watch(viewModeProvider);
            return <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'info',
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Info'),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'password',
                child: ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('Cambia Password'),
                ),
              ),

              if (ruolo == 'ADMIN') const PopupMenuDivider(),

              if (ruolo == 'ADMIN' && currentMode == ViewMode.dashboard)
                const PopupMenuItem<String>(
                  value: 'admin',
                  child: ListTile(
                    leading: Icon(Icons.admin_panel_settings_outlined),
                    title: Text('Amministrazione'),
                  ),
                ),

              if (ruolo == 'ADMIN' && currentMode == ViewMode.admin)
                const PopupMenuItem<String>(
                  value: 'dashboard',
                  child: ListTile(
                    leading: Icon(Icons.dashboard_outlined),
                    title: Text('Torna alla Dashboard'),
                  ),
                ),
            ];
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Tooltip(
              message: ruolo,
              child: Chip(
                avatar: Icon(Icons.person, color: Colors.red.shade700),
                label: Text(
                  displayName,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox(width: 48),
      error: (e, s) => const Icon(Icons.error_outline),
    );
  }

  Widget _buildLogoutButton(WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Logout',
      onPressed: () => ref.read(authProvider.notifier).logout(),
    );
  }
}
