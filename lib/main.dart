import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Audio (Fire and forget)
  // AudioManager.init(); 
  runApp(
    const ProviderScope(
      child: BloodHeroesApp(),
    ),
  );
}
