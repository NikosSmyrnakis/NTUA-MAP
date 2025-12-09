import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import 'place_detail_sheets.dart';
import 'searchbar.dart';

const double initialZoom = 17;

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  // NTUA Zografos
  static const LatLng targetLocation = LatLng(
    37.97772491205569,
    23.783703732406362,
  );

  double markerSize = 17.0;

  /// Markers + πληροφορία για το ποιο sheet θα ανοίξει
  final List<Map<String, dynamic>> markersData = [
    {
      'location': const LatLng(37.97780890501733, 23.784550777141877),
      'title': 'Central Restaurant',
      'type': PlaceType.restaurant,
    },
    {
      'location': const LatLng(37.97847496571573, 23.781970653792584),
      'title': 'Central Library',
      'type': PlaceType.centralLibrary,
    },
    {
      'location': const LatLng(37.97944237389803, 23.78280020609911),
      'title': 'Library ECE',
      'type': PlaceType.eceLibrary,
    },
    {
      'location': const LatLng(37.9791, 23.7833),
      'title': 'Νέο κτ. Ηλεκτρολόγων Μηχανικών',
      'type': PlaceType.building,
      'levelNames': ['Level 00', 'Level 01', 'Level 02', 'Level 03'],
      'floorImages': ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],
      'emoji': '🏢⚡',
    },
  ];

  void _onMapZoomChanged(double zoom) {
    setState(() {
      markerSize = 17.0 + (zoom - initialZoom) * 10;
    });
  }

  void _onMapTapped(LatLng position) {
    debugPrint('Map tapped at: ${position.latitude}, ${position.longitude}');

    // This command removes focus from the currently focused widget (the TextField in SearchBarClass),
    // causing the FocusNode listener to trigger and hide the options.
  }

  void _openPlaceSheet(
    PlaceType type,
    String title, {
    List<String>? levelNames,
    List<String>? floorImages,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlaceBottomSheet(
        type: type,
        title: title,
        levelNames: levelNames,
        floorImages: floorImages,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // ---------------- MAP ----------------
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: targetLocation,
              initialZoom: initialZoom.toDouble(),
              onPositionChanged: (position, hasGesture) {
                _onMapZoomChanged(position.zoom);
              },
              onTap: (tapPosition, latLng) => _onMapTapped(latLng),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.ntuamap',
              ),
              MarkerLayer(
                markers: markersData.map((marker) {
                  return Marker(
                    point: marker['location'] as LatLng,
                    width: marker['emoji'] != null
                        ? markerSize * 2
                        : markerSize,
                    height: marker['emoji'] != null
                        ? markerSize * 2
                        : markerSize,
                    child: GestureDetector(
                      onTap: () {
                        _openPlaceSheet(
                          marker['type'] as PlaceType,
                          marker['title'] as String,
                          levelNames: marker['levelNames'] as List<String>?,
                          floorImages: marker['floorImages'] as List<String>?,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color7.withAlpha(50),
                          border: Border.all(color: color11, width: 2.0),
                        ),
                        child: Center(
                          child: marker['emoji'] != null
                              ? Text(
                                  marker['emoji']!,
                                  style: TextStyle(fontSize: markerSize / 2)
                                      .copyWith(
                                        color: color8,
                                      ), // Adjust size as needed
                                )
                              : null,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // ------------- HEADER + SEARCH ----------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const Column(
              children: [HeaderRow(), SizedBox(height: 10), SearchBarClass()],
            ),
          ),

	// ------------- NEW: CHATBOT FAB ------------- M
          Positioned(
            right: 20,
            bottom: 190, // Placed 70px above the Recenter button (120 + 70)
            child: FloatingActionButton(
              heroTag: "chatBtn", // <--- UNIQUE TAG REQUIRED
              onPressed: () {
                Navigator.pushNamed(context, '/chatbot');
              },
              shape: const CircleBorder(),
              backgroundColor: Colors.blueAccent, // Or use color3/color4 from your globals
              foregroundColor: Colors.white,
              child: const Icon(Icons.chat_bubble_outline),
            ),
          ),


          // ------------- RECENTER FAB -------------
          Positioned(
            right: 20,
            bottom: 120,
            child: FloatingActionButton(
              heroTag: "recenterBtn",
              onPressed: () {
                _mapController.move(targetLocation, initialZoom);
              },
              shape: const CircleBorder(),
              backgroundColor: color3,
              foregroundColor: Colors.black,
              child: const Icon(Icons.send_rounded),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }
}
