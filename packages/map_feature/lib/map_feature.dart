import 'package:flutter/material.dart';
import 'package:shared_core/shared_core.dart';

class MapFeatureApp extends StatelessWidget {
  const MapFeatureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Microfrontend'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🗺️ Map Feature successfully loaded!'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final newLocation = 'Downtown Central'; // This could be dynamic in a real app
                AppEventBus().fire(MapLocationSelectedEvent(newLocation));
                AppStateStore().selectedLocation = newLocation;
              },
              child: const Text('Select Location'),
            ),
          ],
        ),
      ),
    );
  }
}