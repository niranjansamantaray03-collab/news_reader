import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:news_reader/app.dart';
import 'package:news_reader/core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final bookmarksBox = await Hive.openBox<String>(AppConstants.bookmarksBox);
  final cacheBox = await Hive.openBox<String>(AppConstants.cacheBox);
  final prefs = await SharedPreferences.getInstance();

  runApp(
    NewsReaderApp(
      prefs: prefs,
      bookmarksBox: bookmarksBox,
      cacheBox: cacheBox,
    ),
  );
}
