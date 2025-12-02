// ---------------------- BUILDING ----------------------
import 'package:flutter/material.dart';
import '../colors.dart';
import 'place_detail_sheets.dart';
class BuildingSheet extends StatelessWidget {
  final String title;

  const BuildingSheet({required this.title});

  @override
  Widget build(BuildContext context) {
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
        const Center(
          child: Text(
            'School: Electrical Engineering',
            style: TextStyle(
              color: color11,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PhotoRow(),
        const SizedBox(height: 16),
        const Text(
          'Floor Plan',
          style: TextStyle(
            color: color11,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (_) => const _BuildingFloorPlanSheet(),
            );
          },
          child: Container(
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
                    children: const [
                      _LevelRow(levelText: 'Level 03'),
                      _LevelRow(levelText: 'Level 02'),
                      _LevelRow(levelText: 'Level 01'),
                      _LevelRow(levelText: 'Level 00'),
                    ],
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
                    child: Icon(
                      Icons.apartment,
                      color: color11,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelRow extends StatelessWidget {
  final String levelText;

  const _LevelRow({required this.levelText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            levelText,
            style: const TextStyle(color: color11),
          ),
          const Icon(Icons.chevron_right, color: color11, size: 20),
        ],
      ),
    );
  }
}

class _BuildingFloorPlanSheet extends StatelessWidget {
  const _BuildingFloorPlanSheet();

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.55,
      child: Container(
        decoration: const BoxDecoration(
          color: color4,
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
            const Text(
              'Floor Plan',
              style: TextStyle(
                color: color11,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: color2.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.domain,
                      color: color11,
                      size: 60,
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