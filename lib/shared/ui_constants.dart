import 'package:flutter/material.dart';

// Color Palette
const Color kPrimaryBlue = Color(0xFF1E4BA9);
const Color kSecondaryBlue = Color(0xFF366ED8);
const Color kLightBlueBg = Color(0xFFE6EEFA);
const Color kTextPrimary = Color(0xFF121212);
const Color kTextSecondary = Color(0xFF4D4D4D);
const Color kAccentSuccess = Color(0xFF1E90A9);
const Color kErrorRed = Color(0xFFE53935);

// Text Styles
const TextStyle kHeadingStyle = TextStyle(
  fontSize: 24,
  fontWeight: FontWeight.bold,
  color: kTextPrimary,
  letterSpacing: 0.5,
);

const TextStyle kSubheadingStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w600,
  color: kTextSecondary,
);

const TextStyle kBodyTextStyle = TextStyle(
  fontSize: 16,
  color: kTextPrimary,
  height: 1.5,
);

// Decorations
BoxDecoration kCardDecoration = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: kPrimaryBlue.withOpacity(0.05),
      blurRadius: 20,
      offset: const Offset(0, 2),
    ),
  ],
);

// Button Styles
final ButtonStyle kPrimaryButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: kPrimaryBlue,
  foregroundColor: Colors.white,
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  elevation: 2,
);

final ButtonStyle kSecondaryButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: Colors.white,
  foregroundColor: kPrimaryBlue,
  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(color: kPrimaryBlue.withOpacity(0.5)),
  ),
);

// Input Decoration
InputDecoration kTextFieldDecoration({required String label}) => InputDecoration(
  labelText: label,
  labelStyle: const TextStyle(color: kTextSecondary),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: Colors.transparent),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: kPrimaryBlue.withOpacity(0.1)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: kPrimaryBlue, width: 1.5),
  ),
);

// Card Padding
const EdgeInsets kCardPadding = EdgeInsets.all(20.0);
const EdgeInsets kScreenPadding = EdgeInsets.all(16.0);

// Animation Durations
const Duration kFastAnimation = Duration(milliseconds: 200);
const Duration kNormalAnimation = Duration(milliseconds: 300);
const Duration kSlowAnimation = Duration(milliseconds: 500);