// ---------------------- BUILDING ----------------------
import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';

class _LevelRow extends StatelessWidget {
  final String levelText;
  final String sheetTitle;
  final String floorImage;

  const _LevelRow({
    required this.levelText,
    required this.sheetTitle,
    required this.floorImage,
  });

  // Function to show the modal sheet
  void _showFloorPlan(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) =>
          BuildingFloorPlanSheet(title: sheetTitle, floorImage: floorImage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFloorPlan(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(levelText, style: const TextStyle(color: color11)),
            const Icon(Icons.chevron_right, color: color11, size: 20),
          ],
        ),
      ),
    );
  }
}

class BuildingSheet extends StatelessWidget {
  final String title;
  // New input lists for dynamic floor plans
  final List<String> levelNames;
  final List<String> floorImages;

  const BuildingSheet({
    required this.title,
    this.levelNames = const [], // Default to empty list
    this.floorImages = const [], // Default to empty list
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Check if the floor plan section should be visible
    // It must be hidden if either list is empty or if the lengths don't match
    final bool showFloorPlanSection =
        levelNames.isNotEmpty && levelNames.length == floorImages.length;

    // Dynamically generate the list of level rows
    final List<Widget> floorPlanRows = showFloorPlanSection
        ? List.generate(levelNames.length, (index) {
                return _LevelRow(
                  levelText: levelNames[index],
                  // Use string interpolation for the sheet title
                  sheetTitle: '$title - ${levelNames[index]}',
                  floorImage: floorImages[index],
                );
              }).reversed
              .toList() // Reversed so Level 03 is at the top
        : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusRow(isOpen: true),
        const SizedBox(height: 8),
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
        ),
        const SizedBox(height: 4),
        if(title == 'New Building ECE')...[
        const Center(
          child: Text(
            'School: Electrical Engineering',
            style: TextStyle(color: color11, fontSize: 12),
          ),
        ),
        const SizedBox(height: 16),
        const PhotoRow(
        images: [
          AssetImage('assets/ECE/image1.jpg'),
          AssetImage('assets/ECE/image2.jpg'),
          AssetImage('assets/ECE/image3.jpg'),
          AssetImage('assets/ECE/image4.jpg'),
          AssetImage('assets/ECE/image5.jpg'),
        ],
        )],
        const SizedBox(height: 16),

        // --- Conditional Floor Plan Section ---
        if (showFloorPlanSection) ...[
          const Text(
            'Floor Plan',
            style: TextStyle(
              color: color11,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          // Tap functionality removed from the outer container
          // and moved to individual _LevelRow widgets
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color3.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        floorPlanRows, // Insert the dynamically generated rows
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 70,
                  height: 100,
                  decoration: BoxDecoration(
                    color: color2.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.apartment, color: color11, size: 40),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class BuildingFloorPlanSheet extends StatelessWidget {
  final String title;
  final String floorImage;

  const BuildingFloorPlanSheet({
    required this.title,
    required this.floorImage,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Outer container styling (from your original code)
      decoration: const BoxDecoration(
        color: color5,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle (from your original code)
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: color1.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Title (from your original code)
          Text(
            title,
            style: const TextStyle(
              color: color11,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          // --- 🔑 Key Changes Here ---
          Expanded(
            child: ClipRRect(
              // Use ClipRRect to round the image corners
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                // Keep the background color for padding/visual effect
                color: color2.withOpacity(0.8),
                padding: const EdgeInsets.all(
                  8.0,
                ), // Optional: Add padding around the image
                // 1. InteractiveViewer enables zooming and panning
                child: InteractiveViewer(
                  // Optional: Adjust boundaries for zoom/pan
                  boundaryMargin: const EdgeInsets.all(20.0),
                  minScale: 0.5, // Minimum zoom scale (e.g., zoom out to 50%)
                  maxScale: 4.0, // Maximum zoom scale (e.g., zoom in to 400%)
                  // 2. The Image widget loads your asset
                  child: Image.asset(
                    'assets/floors/$floorImage', // <-- Update this path to your actual image path
                    fit: BoxFit
                        .contain, // Ensures the image fits within the bounds initially
                    // If the image is large, consider setting frameBuilder for better loading
                  ),
                ),
              ),
            ),
          ),
          // --- End Key Changes ---
        ],
      ),
    );
  }
}
