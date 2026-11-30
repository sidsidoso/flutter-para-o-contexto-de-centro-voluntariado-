import 'package:flutter/material.dart';

/// Avatar circular com a inicial do voluntário.
/// Cada nome recebe sempre a mesma cor da paleta.
class AvatarVoluntario extends StatelessWidget {
  final String nome;
  final double raio;

  const AvatarVoluntario({super.key, required this.nome, this.raio = 24});

  static const _paleta = [
    Color(0xFF2E7D5B),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFFF4511E),
    Color(0xFF00897B),
    Color(0xFF7CB342),
    Color(0xFF6D4C41),
    Color(0xFFD81B60),
  ];

  static Color corPara(String nome) {
    final n = nome.trim().toLowerCase();
    if (n.isEmpty) return Colors.grey;
    final soma = n.codeUnits.fold<int>(0, (a, b) => a + b);
    return _paleta[soma % _paleta.length];
  }

  @override
  Widget build(BuildContext context) {
    final n = nome.trim();
    final inicial = n.isNotEmpty ? n[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: raio,
      backgroundColor: corPara(nome),
      foregroundColor: Colors.white,
      child: Text(
        inicial,
        style: TextStyle(fontSize: raio * 0.85, fontWeight: FontWeight.bold),
      ),
    );
  }
}
