import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:map_markers/services/database_service.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart'; // Add this at the top

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  static GoogleMapController? externalController;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with AutomaticKeepAliveClientMixin {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  final DatabaseService _dbService = DatabaseService();

  // 1. Define the controller here
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _suggestions = [];

  @override
  bool get wantKeepAlive => true; // Keeps map alive in background

  // It's good practice to dispose of controllers to save memory
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedMarkers(); // Load existing favorites when the map opens
  }

  void _loadSavedMarkers() async {
    // 1. Fetch the list of maps from SQLite
    final List<Map<String, dynamic>> savedItems = await _dbService
        .getFavorites();

    setState(() {
      // 2. Convert each Map into a Marker using your helper function
      _markers = savedItems
          .map((item) => _buildMarkerFromFavorite(item))
          .toSet();
    });

    print("DEBUG: Loaded ${_markers.length} markers onto the map");
  }

  // void _loadSavedMarkers() async {
  //   final savedItems = await _dbService.getFavorites();
  //   setState(() {
  //     _markers = savedItems
  //         .map((item) => _buildMarkerFromFavorite(item))
  //         .toSet();
  //   });
  // }

  void _onSearchChanged(String query) async {
    final results = await _locationService.getAutocomplete(query);
    setState(() {
      _suggestions = results;
    });
  }

  void _saveToFavorites(dynamic place) async {
    if (place == null) return;

    await _dbService.saveFavorite(
      place['display_name'].split(',')[0],
      double.parse(place['lat']),
      double.parse(place['lon']),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${place['display_name'].split(',')[0]} saved!"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // this variable at the top of your state class
  Set<Marker> _markers = {};
  dynamic _currentSelectedPlace;

  void _handleSearchSelection(dynamic place) {
    final double lat = double.parse(place['lat']);
    final double lon = double.parse(place['lon']);
    final LatLng position = LatLng(lat, lon);

    _currentSelectedPlace = place;

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 15.0),
      ),
    );

    setState(() {
      // create and add a new marker
      _markers = {
        Marker(
          markerId: MarkerId(place['place_id'].toString()),
          position: position,
          infoWindow: InfoWindow(
            title: place['display_name'].split(',')[0], // Shows just the name
            snippet: "Tap to save to favorites",
            onTap: () => _saveToFavorites(_currentSelectedPlace),
          ),
        ),
      };
      _suggestions = [];
      _searchController.clear();
    });
  }

  void _handleMapTap(LatLng point) {
    // 1. Update the UI IMMEDIATELY
    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId(point.toString()), // Temporary ID
          position: point,
          infoWindow: const InfoWindow(title: "Saving..."),
        ),
      );
    });

    // 2. SHOW CONFIRMATION SHEET
    _showSaveSheet(point);

    // 2. Now do the heavy lifting (Database Save)
    // try {
    //   await _dbService.saveFavorite(
    //     "Dropped Pin",
    //     point.latitude,
    //     point.longitude,
    //   );

    //   // 3. Refresh the markers from the DB to replace the "temp" one with the "real" one
    //   _loadSavedMarkers();

    //   if (mounted) {
    //     ScaffoldMessenger.of(
    //       context,
    //     ).showSnackBar(const SnackBar(content: Text("Location Saved!")));
    //   }
    // } catch (e) {
    //   print("Error saving: $e");
    // }
  }

  void _saveManualLocation(LatLng point) async {
    try {
      await _dbService.saveFavorite(
        "Dropped Pin",
        point.latitude,
        point.longitude,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Successfully saved to Favorites!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("DEBUG: Database Error -> $e");
    }
  }

  void _showSaveSheet(LatLng point) {
    final TextEditingController _nameController =
        TextEditingController(); // To get user input

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows keyboard to push the sheet up
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Name this Place",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: "e.g. My Favorite Cafe",
                ),
                autofocus: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  String name = _nameController.text.isEmpty
                      ? "Saved Location"
                      : _nameController.text;
                  await _dbService.saveFavorite(
                    name,
                    point.latitude,
                    point.longitude,
                  );
                  Navigator.pop(context);
                  _loadSavedMarkers(); // Sync map
                },
                child: const Text("Save to Favorites"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Marker _buildMarkerFromFavorite(Map<String, dynamic> favorite) {
    return Marker(
      markerId: MarkerId(favorite['id'].toString()),
      position: LatLng(favorite['lat'], favorite['lon']),
      // Ensure consumeTapEvents is false (default) or the Marker logic might fail
      consumeTapEvents: false,
      onTap: () {
        // This MUST trigger the Delete/Remove sheet
        print("DEBUG: Tapped favorite marker: ${favorite['id']}");
        _showDeleteSheet(favorite);
      },
    );
  }

  void _showDeleteSheet(Map<String, dynamic> favorite) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                favorite['name'] ?? "Saved Location",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              // THE DELETE BUTTON
              ElevatedButton.icon(
                onPressed: () async {
                  await _dbService.deleteFavorite(
                    favorite['id'],
                  ); // Call your DB delete logic
                  _loadSavedMarkers(); // Refresh the markers on the map immediately
                  if (mounted) Navigator.pop(context); // Close the sheet
                },
                icon: const Icon(Icons.delete_forever),
                label: const Text("Remove from Favorites"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  void _goToMyLocation() async {
    try {
      // This now works because we defined it in LocationService!
      Position? position = await _locationService.getCurrentLocation();

      if (position != null) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            15.0,
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(48.8566, 2.3522),
              zoom: 13.0,
            ),
            myLocationEnabled: true, // Shows the blue dot
            myLocationButtonEnabled:
                false, // We hide the default button to make our own custom one
            onMapCreated: (controller) {
              _mapController = controller;
              MapScreen.externalController = controller;
            },
            //onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            // 1. Change onLongPress to onTap
            onTap: (LatLng point) {
              print("DEBUG: Map tapped at ${point.latitude}");
              _showSaveSheet(
                point,
              ); // This will only run if you DON'T click a marker
            },
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
              Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer(),
              ),
            },
          ),

          Positioned(
            top: 50, // Added some spacing from the top
            left: 15,
            right: 15,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController, // 2. Link it to your TextField
                  decoration: InputDecoration(
                    hintText: "Search using LocationIQ...",
                    fillColor: Colors.white,
                    filled: true,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
                if (_suggestions.isNotEmpty)
                  // This ensures only the actual list items catch the touch
                  // while the rest of the map remains interactive.
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    margin: const EdgeInsets.only(top: 5), // Small gap
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        final place = _suggestions[index];
                        return ListTile(
                          title: Text(place['display_name']),
                          onTap: () => _handleSearchSelection(place),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            bottom: 30, // Positioned at the bottom
            right: 15,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              onPressed: _goToMyLocation, // The function we will create below
              child: const Icon(Icons.my_location, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
