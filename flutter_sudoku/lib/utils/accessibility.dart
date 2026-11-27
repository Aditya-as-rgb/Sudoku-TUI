import 'dart:math';
import 'package:flutter/material.dart';

class AccessibilityUtils {
  // Calculate luminance of a color (for contrast checking)
  static double _getLuminance(Color color) {
    final double r = color.red / 255.0;
    final double g = color.green / 255.0;
    final double b = color.blue / 255.0;

    final double rLinear = r <= 0.03928
        ? r / 12.92
        : pow((r + 0.055) / 1.055, 2.4).toDouble();
    final double gLinear = g <= 0.03928
        ? g / 12.92
        : pow((g + 0.055) / 1.055, 2.4).toDouble();
    final double bLinear = b <= 0.03928
        ? b / 12.92
        : pow((b + 0.055) / 1.055, 2.4).toDouble();

    return 0.2126 * rLinear + 0.7152 * gLinear + 0.0722 * bLinear;
  }

  // Calculate contrast ratio between two colors
  static double getContrastRatio(Color foreground, Color background) {
    final double lum1 = _getLuminance(foreground);
    final double lum2 = _getLuminance(background);
    final double lighter = max(lum1, lum2).toDouble();
    final double darker = min(lum1, lum2).toDouble();
    return (lighter + 0.05) / (darker + 0.05);
  }

  // Check if color combination meets WCAG AA or AAA standards
  static bool meetsContrastStandard(Color foreground, Color background,
      {bool isLargeText = false, bool isAA = true}) {
    final double ratio = getContrastRatio(foreground, background);
    if (isAA) {
      return isLargeText ? ratio >= 3.0 : ratio >= 4.5;
    } else {
      // AAA
      return isLargeText ? ratio >= 4.5 : ratio >= 7.0;
    }
  }

  // Suggest accessible color alternatives
  static Color getAccessibleForeground(Color background,
      {bool preferLight = true}) {
    final double bgLuminance = _getLuminance(background);
    // If background is dark, suggest light text and vice versa
    return preferLight
        ? (bgLuminance < 0.5 ? Colors.white : Colors.black)
        : (bgLuminance > 0.5 ? Colors.white : Colors.black);
  }
}

// Extension on Color for easier accessibility checking
extension ColorExtensions on Color {
  double get luminance => AccessibilityUtils._getLuminance(this);

  double contrastRatio(Color other) =>
      AccessibilityUtils.getContrastRatio(this, other);

  bool meetsContrastStandard(Color other,
      {bool isLargeText = false, bool isAA = true}) =>
      AccessibilityUtils.meetsContrastStandard(
          this, other,
          isLargeText: isLargeText,
          isAA: isAA);

  Color getAccessibleForeground({bool preferLight = true}) =>
      AccessibilityUtils.getAccessibleForeground(this, preferLight: preferLight);
}