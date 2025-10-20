import 'package:flutter/material.dart';
import '../../../../shared/widgets/responsive_scaffold.dart';
import '../../../assenze/presentation/pages/assenza_page.dart';
import '../../../corsi/presentation/pages/corsi_page.dart';
import '../../../docenti/presentation/pages/docente_page.dart';
import '../../../lezioni/presentation/pages/lezione_page.dart';
import '../../../moduli/presentation/pages/modulo_page.dart';
import '../../../sedi/presentation/pages/sede_page.dart';
import '../../../studenti/presentation/pages/studenti_page.dart';
import '../../../tutor/presentation/pages/tutor_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});
  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;

  // Lista delle pagine di amministrazione
  static const List<Widget> _adminPages = <Widget>[
    StudentiPage(),
    CorsiPage(),
    TutorPage(),
    SedePage(),
    DocentePage(),
    ModuloPage(),
    LezionePage(),
    AssenzaPage(),
  ];

  // Lista dei titoli corrispondenti
  static const List<String> _pageTitles = <String>[
    'Studenti',
    'Corsi',
    'Tutor',
    'Sedi',
    'Docenti',
    'Moduli',
    'Lezioni',
    'Assenze',
  ];

  // Definiamo le voci del menu di navigazione per l'amministrazione
  static const List<NavigationRailDestination> _adminDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.people_outline),
      selectedIcon: Icon(Icons.people),
      label: Text('Studenti'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.book_outlined),
      selectedIcon: Icon(Icons.book),
      label: Text('Corsi'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.supervisor_account_outlined),
      selectedIcon: Icon(Icons.supervisor_account),
      label: Text('Tutor'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.business_outlined),
      selectedIcon: Icon(Icons.business),
      label: Text('Sedi'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.school_outlined),
      selectedIcon: Icon(Icons.school),
      label: Text('Docenti'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.view_module_outlined),
      selectedIcon: Icon(Icons.view_module),
      label: Text('Moduli'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.history_edu_outlined),
      selectedIcon: Icon(Icons.history_edu),
      label: Text('Lezioni'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.person_off_outlined),
      selectedIcon: Icon(Icons.person_off),
      label: Text('Assenze'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: _pageTitles.elementAt(_selectedIndex),
      body: _adminPages.elementAt(_selectedIndex),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      destinations: _adminDestinations,
    );
  }
}
