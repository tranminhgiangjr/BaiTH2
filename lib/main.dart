import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs: prefs);
  runApp(MyApp(storage: storage));
}

class MyApp extends StatefulWidget {
  final StorageService storage;
  const MyApp({super.key, required this.storage});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.storage.getSavedThemeMode();
  }

  Future<void> _toggleTheme() async {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
    await widget.storage.setSavedThemeMode(_themeMode);
  }

  @override
  Widget build(BuildContext context) {
    final base = ColorScheme.fromSeed(seedColor: Colors.indigo);
    final lightScheme = base.copyWith(
      secondary: const Color(0xFFFFC107), // amber accent
      onPrimary: Colors.white,
      primaryContainer: base.primaryContainer,
    );

    final darkBase = ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: Brightness.dark,
    );
    final darkScheme = darkBase.copyWith(secondary: const Color(0xFFFFC107));

    return MaterialApp(
      title: 'Smart Note',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: lightScheme.primary,
          foregroundColor: lightScheme.onPrimary,
          surfaceTintColor: lightScheme.primary,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: lightScheme.secondary,
          foregroundColor: lightScheme.onSecondary,
        ),
        // card styling handled per-widget for compatibility
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: darkScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.primary,
          foregroundColor: darkScheme.onPrimary,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: darkScheme.secondary,
          foregroundColor: darkScheme.onSecondary,
        ),
        // card styling handled per-widget for compatibility
      ),
      themeMode: _themeMode,
      home: HomeScreen(
        storage: widget.storage,
        studentName: 'Trần Minh Giang',
        studentId: '2351160515',
        onToggleTheme: _toggleTheme,
        themeMode: _themeMode,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
