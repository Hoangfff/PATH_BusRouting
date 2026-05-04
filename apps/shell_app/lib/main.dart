import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:map_feature/map_feature.dart' deferred as map_feature;
import 'package:shared_core/shared_core.dart';

void main() {
  runApp(const ShellApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      // This builder creates the persistent UI (Bottom Nav Bar)
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      // The branches represent your tabs. Each branch has its own navigation stack!
      branches: [
        // Tab 0: Home
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        // Tab 1: Map (Lazy Loaded)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              builder: (context, state) => const MapFeatureLoader(),
            ),
          ],
        ),
        // Tab 2: Profile (Coming soon)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) =>
                  const Center(child: Text('👤 Profile MFE (Coming Soon)')),
            ),
          ],
        ),
      ],
    ),
  ],
);

class ShellApp extends StatelessWidget {
  const ShellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(title: 'Path MFE Shell', routerConfig: _router);
  }
}

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell, // This holds the current MFE page
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) {
          // This smoothly switches between your branches/tabs
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _lastLocation = 'None';
  late StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _lastLocation = AppStateStore().selectedLocation;
    _subscription = AppEventBus().on<MapLocationSelectedEvent>().listen((event) {
      if (!mounted) return; // Safety check
      setState(() {
        _lastLocation = event.locationName;
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard (Host)')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome to the Microfrontend Shell!'),
            const SizedBox(height: 20),
            Text(
              'Last selected location: $_lastLocation',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class MapFeatureLoader extends StatelessWidget {
  const MapFeatureLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: map_feature.loadLibrary(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return map_feature.MapFeatureApp();
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
