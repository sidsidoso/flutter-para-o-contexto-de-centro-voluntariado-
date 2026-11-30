import 'package:flutter/material.dart';

import 'screens/lista_registros_screen.dart';

void main() {
  runApp(const CentroVoluntariadoApp());
}

class CentroVoluntariadoApp extends StatelessWidget {
  const CentroVoluntariadoApp({super.key});

  static const Color corPrincipal = Color(0xFF2E7D5B);

  ThemeData _tema(Brightness brilho) {
    final esquema = ColorScheme.fromSeed(
      seedColor: corPrincipal,
      brightness: brilho,
    );
    final escuro = brilho == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor:
          escuro ? esquema.surface : const Color(0xFFF4F7F5),
      appBarTheme: AppBarTheme(
        backgroundColor: escuro ? esquema.surfaceContainer : esquema.primary,
        foregroundColor: escuro ? esquema.onSurface : esquema.onPrimary,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: escuro ? esquema.surfaceContainerHighest : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Centro de Voluntariado',
      debugShowCheckedModeBanner: false,
      theme: _tema(Brightness.light),
      darkTheme: _tema(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const ListaRegistrosScreen(),
    );
  }
}
