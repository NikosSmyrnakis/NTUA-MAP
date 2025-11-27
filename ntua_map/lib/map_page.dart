// lib/map_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'colors.dart'; // Import colors.dart for color variables

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  // New map location for NTUA Zografos, Athens
  static final LatLng targetLocation = LatLng(37.9780615, 23.7828694);
  static final LatLng lesxh = LatLng(37.9777224, 23.78437344);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // 1. === FLUTTER MAP ===
          FlutterMap(
            options: MapOptions(
              center: targetLocation,
              zoom: 16.0,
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
                markers: [
                  Marker(
                    point: lesxh,
                    width: 20,
                    height: 20,
                    child: const Text(
                      '🍔',
                      style: TextStyle(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. === CUSTOM UI ELEMENTS ===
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

          Positioned(
            right: 20,
            bottom: 120,
            child: FloatingActionButton(
              onPressed: () {
                debugPrint('Recenter map pressed');
              },
              shape: const CircleBorder(),
              backgroundColor: color3, // color3 (Blue-Grey)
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

// Widgets for the custom UI elements (same as before, like _HeaderRow, _SearchBar, _CustomBottomNavBar)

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
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color11, // color11 (White)
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color2.withOpacity(0.6), // color2 (Dark Gray)
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color1), // color1 (Gray)
            ),
            child: Row(
              children: [
                Text(
                  'XP:$xp',
                  style: TextStyle(
                    color: color10, // color10 (Yellow)
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.person,
                  color: color11, // color11 (White)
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
          color: color2.withOpacity(0.6), // color2 (Dark Gray)
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: color1), // color1 (Gray)
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: color1), // color1 (Gray)
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: TextStyle(color: color11), // color11 (White)
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color1.withOpacity(0.6), // color1 (Gray)
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Z',
                style: TextStyle(
                  color: color11, // color11 (White)
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.menu, color: color1), // color1 (Gray)
            const SizedBox(width: 8),
            const Icon(Icons.mic, color: color1), // color1 (Gray)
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
        color: color2.withOpacity(0.7), // color2 (Dark Gray)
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
    final color = isSelected ? color11 : color1; // color11 (White), color1 (Gray)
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
