import 'package:flutter/material.dart';

import 'screens/lista_registros_screen.dart';

void main() {
  runApp(const CentroVoluntariadoApp());
}

class CentroVoluntariadoApp extends StatelessWidget {
  const CentroVoluntariadoApp({super.key});

  static const Color corPrincipal = Color(0xFF2E7D5B);

  @override
  Widget build(BuildContext context) {
    final esquema = ColorScheme.fromSeed(seedColor: corPrincipal);

    return MaterialApp(
      title: 'Centro de Voluntariado',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        appBarTheme: AppBarTheme(
          backgroundColor: esquema.primary,
          foregroundColor: esquema.onPrimary,
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const ListaRegistrosScreen(),
    );
  }
}
