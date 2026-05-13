import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

/// The entry point for the application
/// [ProviderScope] is used for Riverpod state managment
void main() {
  runApp(ProviderScope(child: const MainApp()));
}
