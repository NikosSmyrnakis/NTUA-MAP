import 'package:flutter/material.dart';
import 'map_page/map_page.dart'; // Import the MapPage file
import 'globals/colors.dart'; // Import the colors file

void main() {
  runApp(const MapApp());
}

class MapApp extends StatelessWidget {
  const MapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTUAmap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: color3, // Using color3 (Blue-Grey)
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MapPage(), // Use MapPage as the home widget
    );
  }
}
