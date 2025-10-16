import 'package:flutter/material.dart';

// CORRECCIÓN: Ruta ajustada a tu estructura de carpetas.
import 'package:app_apipract01/theme/app_theme.dart';
// CORRECCIÓN: Ruta ajustada a tu estructura de carpetas.
import 'package:app_apipract01/screens/home_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Utiliza el tema que definiste en app_theme.dart
      theme: AppTheme().getTheme(),
      // Esta línea ahora funcionará porque las importaciones son correctas.
      home: const HomeScreen(),
    );
  }
}

