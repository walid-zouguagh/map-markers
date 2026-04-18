# Map Markers 📍

A full-stack Flutter mobile application prototype for managing favorite locations using Google Maps, SQLite, and LocationIQ.

## 🚀 Features

* **Interactive Google Map**: Custom navigation and zoom gestures optimized for mobile.
* **Search Integration**: Real-time location search using the **LocationIQ API**.
* **Favorite Places**: Save any location on the map with a custom name.
* **Local Persistence**: All favorite spots are stored locally on the device using **SQLite**.
* **Seamless Navigation**: Click on a favorite place in the list to "fly" the camera to that exact spot on the map.
* **GPS Integration**: "My Location" button to instantly center the map on your current coordinates.
* **Management**: View, add, and remove favorites with instant UI synchronization.

## 🛠 Tech Stack

* **Frontend**: Flutter (Dart)
* **Maps**: Google Maps Flutter SDK
* **Database**: SQLite (`sqflite` package)
* **API**: LocationIQ (Geocoding & Autocomplete)
* **Geolocator**: Real-time GPS positioning
* **Environment**: Linux (Ubuntu)

## 📦 Installation & Setup

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/walid-zouguagh/map_markers.git
    cd map_markers
    ```

2.  **Add Dependencies**:
    ```bash
    flutter pub add google_maps_flutter sqflite path geolocator http
    ```

3.  **API Configuration**:
    * Add your **Google Maps API Key** in `android/app/src/main/AndroidManifest.xml`.
    * Add your **LocationIQ API Key** in your `location_service.dart`.

4.  **Run the app**:
    ```bash
    flutter run
    ```

## 📂 Project Structure

* `lib/screens/`: Contains Map, Favorites, and Info screens.
* `lib/services/`: Database and Location API logic.
* `lib/main.dart`: Main entry point with Tab navigation and coordination logic.

## 💡 Key Implementations

* **Keep-Alive State**: Uses `AutomaticKeepAliveClientMixin` to ensure the map doesn't reload when switching tabs.
* **Static Controller Pattern**: Enables communication between the Favorites list and the Map camera.
* **Custom Gestures**: Integrated `EagerGestureRecognizer` to prioritize map interaction in complex layouts.

---
Developed by **Walid Zouguagh**
