import 'package:flutter/material.dart';
import 'package:client/app.dart';
import 'package:client/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDI();
  runApp(const App());
}
