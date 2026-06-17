import 'package:flutter/material.dart';
import 'package:json_prettier/app.dart';
import 'package:json_prettier/app_info.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInfo.init();

  runApp(const App());
}
