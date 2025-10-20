import 'package:flutter/material.dart';
import '../../../../shared/widgets/responsive_scaffold.dart';
import '../../../registro/presentation/pages/bacheca_page.dart';
import '../../../registro/presentation/pages/registro_giornaliero_page.dart';

class DocenteTutorDashboardPage extends StatefulWidget {
  const DocenteTutorDashboardPage({super.key});
  @override
  State<DocenteTutorDashboardPage> createState() =>
      _DocenteTutorDashboardPageState();
}

class _DocenteTutorDashboardPageState extends State<DocenteTutorDashboardPage> {
  int _selectedIndex = 0;

  // Lista delle pagine per docenti e tutor
  static const List<Widget> _pages = <Widget>[
    BachecaPage(),
    RegistroGiornalieroPage(),
  ];

  // Lista dei titoli corrispondenti
  static const List<String> _pageTitles = <String>[
    'Bacheca',
    'Registro Giornaliero',
  ];

  // Definiamo le voci del menu di navigazione
  static const List<NavigationRailDestination> _destinations = [
    NavigationRailDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: Text('Bacheca'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.calendar_month_outlined),
      selectedIcon: Icon(Icons.calendar_month),
      label: Text('Registro'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: _pageTitles.elementAt(_selectedIndex),
      body: _pages.elementAt(_selectedIndex),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      destinations: _destinations,
    );
  }
}
