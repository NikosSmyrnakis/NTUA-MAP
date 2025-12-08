import 'package:flutter/material.dart';
import '../globals/colors.dart'; // Importing colors from your colors.dart
import 'package:google_fonts/google_fonts.dart';

/// Define font size and weight styles

// Regular font size
const double fontSizeSmall = 12.0;
const double fontSizeMedium = 16.0;
const double fontSizeLarge = 20.0;
const double fontSizeExtraLarge = 40.0;

// Font weights
const FontWeight fontWeightLight = FontWeight.w300;
const FontWeight fontWeightRegular = FontWeight.w400;
const FontWeight fontWeightMedium = FontWeight.w500;
const FontWeight fontWeightBold = FontWeight.w700;

/// Define text styles

// Small Text Style
TextStyle smallTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeSmall,
    fontWeight: fontWeightRegular,
    color: color ?? color8,
  );
}

// Medium Text Style
TextStyle mediumTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: fontWeightRegular,
    color: color ?? color8,
  );
}

// Large Text Style
TextStyle largeTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeLarge,
    fontWeight: fontWeightMedium,
    color: color ?? color8,
  );
}

// Extra Large Text Style (used for headers or titles)
TextStyle extraLargeTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeExtraLarge,
    fontWeight: fontWeightBold,
    color: color ?? color8,
  );
}

// Bold Text Style
TextStyle boldTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: fontWeightBold,
    color: color ?? color8,
  );
}

/// SUPER BUBBLY style for roadmap numbers
///
/// Tip: if you add a custom font in pubspec (e.g. "RoadmapBubble"),
/// set `fontFamily: 'RoadmapBubble'` below.

TextStyle bubblyNumberTextStyle({
  double fontSize = fontSizeExtraLarge,
  Color? color,
}) {
  return GoogleFonts.fredoka(
    // very round / bubbly font
    fontSize: fontSize,
    fontWeight: FontWeight.w800, // extra thick
    letterSpacing: 1.5,
    height: 1.0,
    color: color ?? Colors.white,
    shadows: [
      Shadow(
        // tiny shadow = fake outline / extra volume
        offset: const Offset(0, 2),
        blurRadius: 0,
        color: Colors.black.withOpacity(0.25),
      ),
    ],
  );
}
