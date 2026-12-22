import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/account_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/modules/personal_modules.dart';
import 'screens/modules_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/tips_screen.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await AuthService.tryInitFirebase();
  runApp(const HisabApp());
}

class HisabApp extends StatelessWidget {
  const HisabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: StorageService.settingsBox.listenable(),
      builder: (context, Box _, __) {
        return MaterialApp(
          title: 'Hisab',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: StorageService.themeMode,
          home: const _AuthGate(),
        );
      },
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _skippedOffline = false;

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isFirebaseReady || _skippedOffline) {
      return const MainShell();
    }
    return StreamBuilder<User?>(
      stream: AuthService.authStateChanges,
      builder: (context, snapshot) {
        final user = snapshot.data ?? AuthService.currentUser;
        if (user != null) {
          return const MainShell();
        }
        return AuthScreen(
          onSkip: () => setState(() => _skippedOffline = true),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  int _statsPeriod = 1;

  void _openStats(int periodIndex) {
    setState(() {
      _statsPeriod = periodIndex;
      _tabIndex = 1;
    });
  }

  void _openModule(String moduleId) {
    if (moduleId == 'debt') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DebtScreen()),
      );
    } else if (moduleId == 'savings') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SavingsScreen()),
      );
    } else {
      setState(() => _tabIndex = 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenStats: _openStats,
        onOpenModule: _openModule,
      ),
      StatisticsScreen(initialPeriod: _statsPeriod),
      const ModulesScreen(),
      const TipsScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.darkCard
              : AppTheme.lightCard,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.darkBorder
                  : AppTheme.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Statistics',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Modules',
          ),
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article_rounded),
            label: 'Tips',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
      ),
      ),
    );
  }
}
