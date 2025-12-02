// lib/map_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'colors.dart';
import 'place_detail_sheets.dart';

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
                _HeaderRow(title: 'Main-Map', xp: 126),
                SizedBox(height: 10),
                _SearchBar(),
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
      bottomNavigationBar: const _CustomBottomNavBar(),
    );
  }
}

// =======================================================
//       CUSTOM UI WIDGETS (HEADER, SEARCH, NAVBAR)
// =======================================================

class _HeaderRow extends StatelessWidget {
  final String title;
  final int xp;

  const _HeaderRow({required this.title, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color2.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color1),
            ),
            child: Row(
              children: [
                Text(
                  'XP:$xp',
                  style: const TextStyle(
                    color: color10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.person,
                  color: color11,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color2.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: color1),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: color1),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: const TextStyle(color: color11),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color1.withOpacity(0.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Z',
                style: TextStyle(
                  color: color11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.menu, color: color1),
            const SizedBox(width: 8),
            const Icon(Icons.mic, color: color1),
          ],
        ),
      ),
    );
  }
}

class _CustomBottomNavBar extends StatelessWidget {
  const _CustomBottomNavBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: color2.withOpacity(0.7),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      padding: EdgeInsets.only(
        top: 8.0,
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(icon: Icons.location_on, label: 'Map', isSelected: true),
          _NavBarItem(icon: Icons.people, label: 'Connect'),
          _NavBarItem(icon: Icons.chat_bubble_outline, label: 'ChatBot'),
          _NavBarItem(icon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;

  const _NavBarItem({
    required this.icon,
    required this.label,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected ? color11 : color1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
