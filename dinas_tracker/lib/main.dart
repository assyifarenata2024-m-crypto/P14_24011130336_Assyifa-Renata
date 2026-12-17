import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/trip_repository.dart';
import 'pages/map_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox(TripRepository.boxName);
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MapPage(),
  ));
}