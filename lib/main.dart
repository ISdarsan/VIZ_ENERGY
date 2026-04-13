import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme.dart';
import 'pages/dashboard_page.dart';
import 'pages/insights_page.dart';
import 'pages/controls_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // TODO: Replace with your actual Supabase credentials
  await Supabase.initialize(
    url: 'https://lpsyjncpfgcekpvbkhpp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxwc3lqbmNwZmdjZWtwdmJraHBwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzYwMjEwMzgsImV4cCI6MjA5MTU5NzAzOH0.sK6vdtqUTygGDf68tQmCJg83J1qON878Xk4lArvd2yA',
  );

  runApp(const VizEnergyApp());
}

class VizEnergyApp extends StatelessWidget {
  const VizEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viz Energy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const InsightsPage(),
    const ControlsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: AppTheme.slateBlack,
          selectedItemColor: AppTheme.cyberCyan,
          unselectedItemColor: Colors.white.withOpacity(0.3),
          showSelectedLabels: true,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard, shadows: [Shadow(color: AppTheme.cyberCyan, blurRadius: 10)]),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics, shadows: [Shadow(color: AppTheme.cyberCyan, blurRadius: 10)]),
              label: 'Insights',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_remote_outlined),
              activeIcon: Icon(Icons.settings_remote, shadows: [Shadow(color: AppTheme.royalPurple, blurRadius: 10)]),
              label: 'Controls',
            ),
          ],
        ),
      ),
    );
  }
}
