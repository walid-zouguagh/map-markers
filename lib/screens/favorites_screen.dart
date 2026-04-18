import 'package:flutter/material.dart';
import '../services/database_service.dart';

class FavoritesScreen extends StatefulWidget {
  // Add a callback to tell the MainScreen to switch to the Map tab
  final Function(double lat, double lon)? onNavigateToMap;

  const FavoritesScreen({super.key, this.onNavigateToMap});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final DatabaseService _dbService = DatabaseService();

  // Helper to refresh the UI after a deletion
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We removed the AppBar here because your MainScreen usually has one
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dbService.getFavorites(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("List is empty. Try saving a spot!"),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              return ListTile(
                // Task 2: Changed to blue location icon
                leading: const Icon(Icons.location_on, color: Colors.blue),
                
                // Task 1: Name from DB (Now includes your custom names)
                title: Text(
                  item['name'], 
                  style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                
                subtitle: Text(
                  "Lat: ${item['lat'].toStringAsFixed(4)}, Lon: ${item['lon'].toStringAsFixed(4)}",
                ),

                // Task 3: Remove favorite from list
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    await _dbService.deleteFavorite(item['id']);
                    _refresh(); // Refresh the list immediately
                    
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Location removed")),
                      );
                    }
                  },
                ),

                // Task 4: Click to show on Map
                onTap: () {
                  if (widget.onNavigateToMap != null) {
                    widget.onNavigateToMap!(item['lat'], item['lon']);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}