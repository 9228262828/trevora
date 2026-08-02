import 'package:flutter/material.dart';
import 'models/models.dart';
import 'services/app_service.dart';
import 'screens/home_screen.dart';
import 'screens/trips_screen.dart';
import 'screens/trip_detail_screens.dart';
import 'screens/settings_screen.dart';
import 'widgets/forms.dart';

class TrevoraApp extends StatefulWidget {
  const TrevoraApp({super.key});

  @override State<TrevoraApp> createState() => _TrevoraAppState();
}

class _TrevoraAppState extends State<TrevoraApp> {
  final service = AppService();

  @override void initState() {
    super.initState();
    service.load();
  }

  @override void dispose() {
    service.dispose();
    super.dispose();
  }

  @override Widget build(BuildContext c) =>
      AnimatedBuilder(animation: service, builder: (c, _) {
        if (!service.loaded) return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())));
        return MaterialApp(debugShowCheckedModeBanner: false,
            title: 'Trevora',
            themeMode: service.settings.themeMode,
            theme: ThemeData(useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF0F766E))),
            darkTheme: ThemeData(useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                    seedColor: const Color(0xFF14B8A6),
                    brightness: Brightness.dark)),
            home: Shell(service: service));
      });
}

class Shell extends StatefulWidget {
  final AppService service;

  const Shell({super.key, required this.service});

  @override State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  Future<void> createTrip() async {
    final r = await showModalBottomSheet<Trip>(
        context: context, isScrollControlled: true,
        builder: (_) =>
            TripFormSheet(
                defaultCurrency: widget.service.settings.defaultCurrency));
    if (!mounted || r == null) return;
    await widget.service.addTrip(r);
    if (mounted) setState(() => index = 1);
  }

  void openTrip(Trip t) =>
      Navigator.push(context, MaterialPageRoute(
          builder: (_) => TripHubScreen(service: widget.service, trip: t)));

  @override Widget build(BuildContext c) {
    final pages = [
      HomeScreen(service: widget.service, onCreateTrip: createTrip),
      TripsScreen(service: widget.service, onOpenTrip: openTrip),
      SettingsScreen(service: widget.service)];
    return Scaffold(body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (v) => setState(() => index = v),
            destinations: const[
              NavigationDestination(
                  icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.flight_outlined), label: 'Trips'),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined), label: 'Settings')
            ])
    );
  }
}
