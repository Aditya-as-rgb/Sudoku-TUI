import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sudoku_flutter/app.dart';

Future<void> _initializeHive() async {
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);

  // Open boxes
  await Hive.openBox('settingsBox');
  await Hive.openBox('statsBox');
  await Hive.openBox('ongoingGameBox');
  await Hive.openBox('themesBox');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeHive();
  runApp(
    ProviderScope(
      child: const SudokuApp(),
    ),
  );
}