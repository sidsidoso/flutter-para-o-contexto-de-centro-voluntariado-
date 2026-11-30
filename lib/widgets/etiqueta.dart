import 'package:flutter/material.dart';

/// Pequena etiqueta arredondada com ícone e texto (Projeto / Turno).
class Etiqueta extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Color fundo;
  final Color frente;

  const Etiqueta({
    super.key,
    required this.icone,
    required this.texto,
    required this.fundo,
    required this.frente,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 15, color: frente),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(color: frente, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
