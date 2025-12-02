import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/Header.dart';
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
  static final LatLng targetLocation =
      LatLng(37.97772491205569, 23.783703732406362);

  double markerSize = 17.0;

  /// Markers + πληροφορία για το ποιο sheet θα ανοίξει
  final List<Map<String, dynamic>> markersData = [
    {
      'location': LatLng(37.97780890501733, 23.784550777141877),
      'title': 'Central Restaurant',
      'type': PlaceType.restaurant,
    },
    {
      'location': LatLng(37.97847496571573, 23.781970653792584),
      'title': 'Central Library',
      'type': PlaceType.centralLibrary,
    },
    {
      'location': LatLng(37.97944237389803, 23.78280020609911),
      'title': 'Library ECE',
      'type': PlaceType.eceLibrary,
    },
    {
      'location': LatLng(37.9791, 23.7833),
      'title': 'Building Z',
      'type': PlaceType.building,
    },
  ];

  void _onMapZoomChanged(double zoom) {
    setState(() {
      markerSize = 17.0 + (zoom - initialZoom) * 10;
    });
  }

  void _onMapTapped(LatLng position) {
    debugPrint('Map tapped at: ${position.latitude}, ${position.longitude}');
  }

  void _openPlaceSheet(PlaceType type, String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlaceBottomSheet(
        type: type,
        title: title,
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
                if (position.zoom != null) {
                  _onMapZoomChanged(position.zoom!);
                }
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
                    width: markerSize,
                    height: markerSize,
                    child: GestureDetector(
                      onTap: () {
                        _openPlaceSheet(
                          marker['type'] as PlaceType,
                          marker['title'] as String,
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color7.withAlpha(50),
                          border: Border.all(
                            color: color11,
                            width: 2.0,
                          ),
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
              children: [
                HeaderRow(title: 'NTUA MAP', xp: 126, titleColor: color14,),
                SizedBox(height: 10),
                SearchBarClass(),
              ],
            ),
          ),

          // ------------- RECENTER FAB -------------
          Positioned(
            right: 20,
            bottom: 120,
            child: FloatingActionButton(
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
      bottomNavigationBar: const CustomBottomNavBar(),
    );
  }
}


