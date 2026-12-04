import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexoraApp());
}

class NexoraApp extends StatefulWidget {
  const NexoraApp({super.key});

  @override
  State<NexoraApp> createState() => NexoraAppState();
}

class NexoraAppState extends State<NexoraApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  Color _seedColor = const Color(0xFF8B7CFF);

  void updateAppearance(ThemeMode mode, Color color) {
    setState(() {
      _themeMode = mode;
      _seedColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXORA',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(_seedColor),
      darkTheme: AppTheme.dark(_seedColor),
      home: HomeScreen(
        themeMode: _themeMode,
        seedColor: _seedColor,
        onAppearanceChanged: updateAppearance,
      ),
    );
  }
}
