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

  final ValueNotifier<double> _markerSize = ValueNotifier<double>(17.0);

  static const LatLng targetLocation = LatLng(
    37.97772491205569,
    23.783703732406362,
  );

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
      'title': 'New Building ECE',
      'type': PlaceType.building,
      'levelNames': ['Level 00', 'Level 01', 'Level 02', 'Level 03'],
      'floorImages': ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],
      'emoji': '🏢⚡',
    },
  ];

  @override
  void dispose() {
    _markerSize.dispose();
    super.dispose();
  }

  void _zoomToMarker(LatLng point) {
    final currentZoom = _mapController.camera.zoom;
    final targetZoom = (currentZoom < 18.5) ? 18.5 : currentZoom;
    _mapController.move(point, targetZoom);
  }

  void _onMapZoomChanged(double zoom) {
    final s = 17.0 + (zoom - initialZoom) * 10;
    final newSize = (s.clamp(8.0, 48.0)).toDouble();
    if ((newSize - _markerSize.value).abs() < 0.25) return;
    _markerSize.value = newSize;
  }

  void _onMapTapped(LatLng position) {
    debugPrint('Map tapped at: ${position.latitude}, ${position.longitude}');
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
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: targetLocation,
              initialZoom: initialZoom.toDouble(),

              // ✅ IMPORTANT: prevent zooming out too far (Web freeze)
              minZoom: 15.0,
              maxZoom: 20.0,

              onPositionChanged: (position, hasGesture) {
                final z = position.zoom;
                if (z == null) return;
                _onMapZoomChanged(z);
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

                // ✅ IMPORTANT: reduce tile churn / requests
                maxNativeZoom: 19,
                keepBuffer: 1, // lower = fewer offscreen tiles
              ),
              ValueListenableBuilder<double>(
                valueListenable: _markerSize,
                builder: (_, markerSize, __) {
                  return MarkerLayer(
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
                              floorImages:
                                  marker['floorImages'] as List<String>?,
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
                                      style: TextStyle(
                                        fontSize: markerSize / 2,
                                        color: color8,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const HeaderRow(),
                const SizedBox(height: 10),
                SearchBarClass(
                  places: markersData,
                  onPlaceSelected: _zoomToMarker,
                ),
              ],
            ),
          ),

          Positioned(
            right: 20,
            bottom: 190,
            child: FloatingActionButton(
              heroTag: "chatBtn",
              onPressed: () {
                Navigator.pushNamed(context, '/chatbot');
              },
              shape: const CircleBorder(),
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              child: const Icon(Icons.chat_bubble_outline),
            ),
          ),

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
