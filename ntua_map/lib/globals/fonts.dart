import 'package:flutter/material.dart';
import '../globals/colors.dart'; // Importing colors from your colors.dart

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
    color: color ?? color8, // Default color is black (color8)
  );
}

// Medium Text Style
TextStyle mediumTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: fontWeightRegular,
    color: color ?? color8, // Default color is black (color8)
  );
}

// Large Text Style
TextStyle largeTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeLarge,
    fontWeight: fontWeightMedium,
    color: color ?? color8, // Default color is black (color8)
  );
}

// Extra Large Text Style (used for headers or titles)
TextStyle extraLargeTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeExtraLarge,
    fontWeight: fontWeightBold,
    color: color ?? color8, // Default color is black (color8)
  );
}

// Bold Text Style
TextStyle boldTextStyle({Color? color}) {
  return TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: fontWeightBold,
    color: color ?? color8, // Default color is black (color8)
  );
}
