import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class PlatformUtils {
  // Get the appropriate directory for storing app data
  static Future<String> getAppDataDirectory() async {
    if (kIsWeb) {
      // For web, we'll use a different approach (local storage or IndexedDB)
      // This is a placeholder - actual implementation would use web storage
      return '';
    } else {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      return appDocDir.path;
    }
  }

  // Get the path for the storage file
  static Future<String> getStorageFilePath(String filename) async {
    final String dir = await getAppDataDirectory();
    return '$dir/$filename';
  }

  // Check if running on Android
  static bool get isAndroid =>
      !kIsWeb && Platform.isAndroid;

  // Check if running on iOS
  static bool get isIOS =>
      !kIsWeb && Platform.isIOS;

  // Check if running on desktop
  static bool get isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  // Check if running on web
  static bool get isWeb => kIsWeb;

  // Get device pixel ratio for high-density screens
  static double getPixelRatio(BuildContext context) =>
      MediaQuery.of(context).devicePixelRatio;

  // Check if accessibility features are enabled (like high contrast text)
  static bool get isAccessibilityEnabled =>
      // This would check system accessibility settings
      // For now, return false as placeholder
      false;
}

// Helper function to get platform-appropriate storage directory
Future<String> getPlatformStorageDirectory() async =>
    await PlatformUtils.getAppDataDirectory();

// Helper function to get storage file path
Future<String> getStorageFilePath(String filename) async =>
    await PlatformUtils.getStorageFilePath(filename);