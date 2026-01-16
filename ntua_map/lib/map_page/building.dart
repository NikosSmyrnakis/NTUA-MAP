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
      behavior: HitTestBehavior.opaque, // ✅ full row clickable (incl. empty space)
      onTap: () => _showFloorPlan(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: SizedBox(
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                levelText,
                style: const TextStyle(
                  color: color11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(Icons.chevron_right, color: color11, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class BuildingSheet extends StatelessWidget {
  final String title;

  // Floor plans
  final List<String> levelNames;
  final List<String> floorImages;

  // ✅ Building image shown on the left of the Floor Plan card (cropped)
  final String? buildingImageAsset; // e.g. 'assets/ECE/building.png'

  // ✅ How much to crop from the left (more negative = more crop)
  final List<double> buildingImageTransform; // e.g. 22

  const BuildingSheet({
    required this.title,
    this.levelNames = const [],
    this.floorImages = const [],
    this.buildingImageAsset,
    this.buildingImageTransform = const [],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool showFloorPlanSection =
        levelNames.isNotEmpty && levelNames.length == floorImages.length;

    // Keep your original reversed logic (Level 03 on top if you pass 00..03)
    final List<Widget> floorPlanRows = showFloorPlanSection
        ? List.generate(levelNames.length, (index) {
            return _LevelRow(
              levelText: levelNames[index],
              sheetTitle: '$title - ${levelNames[index]}',
              floorImage: floorImages[index],
            );
          }).reversed.toList()
        : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //const StatusRow(isOpen: true),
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

        if (title == 'New Building ECE') ...[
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
          ),
        ],

        const SizedBox(height: 16),

        // --- Floor Plan Section (LIKE YOUR SCREENSHOT) ---
        if (showFloorPlanSection) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color3.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 0),
                    child: Text(
                      'Floor Plan',
                      style: TextStyle(
                        color: color11,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                Row(
                  children: [
                    // LEFT: building image (cropped from the left)
                    SizedBox(
                      width: 150,
                      height: 260,
                      child: (buildingImageAsset == null)
                          ? Container(
                              decoration: BoxDecoration(
                                color: color2.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: Icon(Icons.apartment,
                                    color: color11, size: 40),
                              ),
                            )
                          : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ClipRect(
                              child: Transform.translate(
                                offset: Offset(-buildingImageTransform[0], buildingImageTransform[1]),
                                child: Transform.scale(
                                  scale: buildingImageTransform[2], // ✅ change this (e.g. 1.05–1.4)
                                  alignment: Alignment.centerLeft,
                                  child: Image.asset(
                                    buildingImageAsset!,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),

                    ),

                    const SizedBox(width: 12),

                    // RIGHT: the level rows with dividers
                    Expanded(
                      child: Column(
                        children: List.generate(floorPlanRows.length, (i) {
                          return Column(
                            children: [
                              floorPlanRows[i],
                              if (i != floorPlanRows.length - 1)
                                Divider(
                                  height: 5,
                                  thickness: 1,
                                  color: color11.withOpacity(0.25),
                                ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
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

  /// ίδιο concept με PlaceBottomSheet
  /// π.χ. coef: 0.9
  final double? coef;

  const BuildingFloorPlanSheet({
    required this.title,
    required this.floorImage,
    this.coef,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;

    // ίδια λογική ύψους με PlaceBottomSheet
    final double heightFactor = (666 / screenHeight) * (coef ?? 1);

    return FractionallySizedBox(
      heightFactor: heightFactor,
      child: Container(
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
            Text(
              title,
              style: const TextStyle(
                color: color11,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  color: color2.withOpacity(0.8),
                  padding: const EdgeInsets.all(8.0),
                  child: InteractiveViewer(
                    panEnabled: true,
                    scaleEnabled: true,
                    constrained: true,
                    boundaryMargin: const EdgeInsets.all(80.0),
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SizedBox(
                          width: constraints.maxWidth,
                          height: constraints.maxHeight,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Image.asset('assets/floors/$floorImage'),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
