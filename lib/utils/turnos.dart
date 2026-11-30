import 'package:flutter/material.dart';

/// Categorias usadas para filtrar e exibir ícones de turno.
/// O campo Turno continua sendo texto livre; isto só interpreta o texto.
enum CategoriaTurno { manha, tarde, noite, outro }

CategoriaTurno categoriaDoTurno(String turno) {
  final t = turno.trim().toLowerCase();
  if (t.contains('manh')) return CategoriaTurno.manha;
  if (t.contains('tard')) return CategoriaTurno.tarde;
  if (t.contains('noit')) return CategoriaTurno.noite;
  return CategoriaTurno.outro;
}

String rotuloDaCategoria(CategoriaTurno c) {
  switch (c) {
    case CategoriaTurno.manha:
      return 'Manhã';
    case CategoriaTurno.tarde:
      return 'Tarde';
    case CategoriaTurno.noite:
      return 'Noite';
    case CategoriaTurno.outro:
      return 'Outros';
  }
}

IconData iconeDaCategoria(CategoriaTurno c) {
  switch (c) {
    case CategoriaTurno.manha:
      return Icons.wb_twilight;
    case CategoriaTurno.tarde:
      return Icons.wb_sunny_outlined;
    case CategoriaTurno.noite:
      return Icons.nights_stay_outlined;
    case CategoriaTurno.outro:
      return Icons.schedule;
  }
}

IconData iconeDoTurno(String turno) => iconeDaCategoria(categoriaDoTurno(turno));
