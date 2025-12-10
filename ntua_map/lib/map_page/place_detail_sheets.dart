// lib/place_detail_sheets.dart

import 'package:flutter/material.dart';
import 'restaurant.dart';
import 'library.dart';
import 'building.dart';
import '../globals/colors.dart';

enum PlaceType { restaurant, centralLibrary, eceLibrary, building }

class PlaceBottomSheet extends StatelessWidget {
  final PlaceType type;
  final String title;
  final List<String>? levelNames;
  final List<String>? floorImages;

  const PlaceBottomSheet({
    super.key,
    required this.type,
    required this.title,
    this.levelNames,
    this.floorImages,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final shortestSide = media.size.shortestSide;
    final screenHeight = media.size.height;
    final isLandscape = media.orientation == Orientation.landscape;
    final isTabletOrDesktop = shortestSide >= 600;

    // New condition: device is small AND portrait AND short height
    final bool isSmallPhone = false;
        //!isTabletOrDesktop && !isLandscape && screenHeight < 600;

    // Παλιά λογική ύψους (για tablet / desktop / landscape)
    final double heightFactor = (isTabletOrDesktop || isLandscape) ? 0.9 : 0.55;

    // 👉 Σε μικρά κινητά: DraggableScrollableSheet + scrollable content
    if (isSmallPhone) {
      return DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: color5, // το ανοιχτό γαλαζο-πράσινο
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // μικρή "γραμμούλα" για drag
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
                // όλο το περιεχόμενο scrollable με το controller του sheet
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: _buildContent(context),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    // 👉 Σε tablet / desktop / landscape: ίδια συμπεριφορά με πριν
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
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (type) {
      case PlaceType.restaurant:
        return RestaurantSheet(title: title);
      case PlaceType.centralLibrary:
        return LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 8pm',
        );
      case PlaceType.eceLibrary:
        return LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 6pm',
        );
      case PlaceType.building:
        return BuildingSheet(
          title: title,
          levelNames: levelNames ?? [],
          floorImages: floorImages ?? [],
        );
    }
  }
}

// ---------------------- COMMON SMALL WIDGETS ----------------------

class StatusRow extends StatelessWidget {
  final bool isOpen;

  const StatusRow({super.key, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isOpen ? Colors.green.shade500 : Colors.red.shade400,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isOpen ? 'Open' : 'Closed',
            style: const TextStyle(color: color11, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class PhotoRow extends StatelessWidget {
  final List<ImageProvider> images;

  const PhotoRow({
    super.key,
    required this.images,
  });

  void _openGallery(BuildContext context, int initialIndex) {
    showDialog(
      context: context,
      barrierDismissible: true, // tap έξω για κλείσιμο
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        final pageController = PageController(initialPage: initialIndex);

        return Center(
          child: FractionallySizedBox(
            widthFactor: 0.9,  // λίγο μικρότερο από full width
            heightFactor: 0.6, // και από height
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PageView.builder(
                  controller: pageController,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Container(
                      color: Colors.black,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Image(
                          image: images[index],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Για το layout σου θεωρώ ότι έχεις 5 εικόνες.
    // Αν έχεις λιγότερες, βάλε checks ή άλλαξε το layout.
    return SizedBox(
      height: 130,
      child: Row(
        children: [
          _PhotoBox(
            isBig: true,
            image: images[0],
            onTap: () => _openGallery(context, 0),
          ),
          const SizedBox(width: 15),
          Column(
            children: [
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[1],
                onTap: () => _openGallery(context, 1),
              ),
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[2],
                onTap: () => _openGallery(context, 2),
              ),
            ],
          ),
          const SizedBox(width: 15),
          Column(
            children: [
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[3],
                onTap: () => _openGallery(context, 3),
              ),
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[4],
                onTap: () => _openGallery(context, 4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  final bool isBig;
  final ImageProvider? image;
  final VoidCallback? onTap;

  const _PhotoBox({
    this.isBig = false,
    this.image,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isBig ? 160 : 60,
        height: isBig ? 120 : 56,
        decoration: BoxDecoration(
          color: color3.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: image != null
              ? Image(
                  image: image!,
                  fit: BoxFit.cover,
                )
              : const Icon(
                  Icons.image,
                  size: 18,
                  color: color11,
                ),
        ),
      ),
    );
  }
}


class EmojiRow extends StatelessWidget {
  const EmojiRow({super.key});

  @override
  Widget build(BuildContext context) {
    const emojis = ['😞', '😕', '😐', '🙂', '😄'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: emojis
          .map((e) => Text(e, style: const TextStyle(fontSize: 26)))
          .toList(),
    );
  }
}
