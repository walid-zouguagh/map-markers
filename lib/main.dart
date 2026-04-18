import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'screens/map_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/info_screen.dart';

void main() {
  runApp(const MapMarkersApp());
}

class MapMarkersApp extends StatelessWidget {
  const MapMarkersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Map Markers',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

// main.dart

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // length: 3 because you have Map, Favorites, Info
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map Markers'),
        bottom: TabBar(
          controller: _tabController, // Link the controller
          tabs: const [
            Tab(icon: Icon(Icons.map), text: "Map"),
            Tab(icon: Icon(Icons.favorite), text: "Favorites"),
            Tab(icon: Icon(Icons.info), text: "Info"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController, // Link the controller
        children: [
          const MapScreen(),

          // THIS IS THE IMPORTANT PART
          FavoritesScreen(
            onNavigateToMap: (lat, lon) async {
              // 1. Switch tab
              _tabController.animateTo(0);

              // 2. Wait for the transition to finish (150ms-200ms is safer)
              await Future.delayed(const Duration(milliseconds: 200));

              // 3. Move the camera
              if (MapScreen.externalController != null) {
                MapScreen.externalController!.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(lat, lon),
                    16.0, // High zoom level to see the street
                  ),
                );
              } else {
                // If this prints, the MapScreen was destroyed or not created yet
                print(
                  "DEBUG: Controller is null! MapScreen is not being kept alive.",
                );
              }
            },
          ),

          const InfoScreen(),
        ],
      ),
    );
  }
}
