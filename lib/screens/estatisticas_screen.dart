import 'package:flutter/material.dart';

import '../models/registro.dart';
import '../utils/turnos.dart';
import '../widgets/avatar_voluntario.dart';

/// Tela de estatísticas: resumo dos registros que estão em memória.
class EstatisticasScreen extends StatelessWidget {
  final List<Registro> registros;

  const EstatisticasScreen({super.key, required this.registros});

  /// Conta quantas vezes cada valor aparece (ignorando maiúsculas e espaços)
  /// e devolve do maior para o menor, mantendo a grafia da 1ª ocorrência.
  static List<MapEntry<String, int>> _contar(Iterable<String> valores) {
    final contagem = <String, int>{};
    final grafia = <String, String>{};
    for (final v in valores) {
      final chave = v.trim().toLowerCase();
      grafia.putIfAbsent(chave, () => v.trim());
      contagem[chave] = (contagem[chave] ?? 0) + 1;
    }
    final lista = contagem.entries
        .map((e) => MapEntry(grafia[e.key]!, e.value))
        .toList()
      ..sort((a, b) {
        final c = b.value.compareTo(a.value);
        return c != 0 ? c : a.key.toLowerCase().compareTo(b.key.toLowerCase());
      });
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    final porProjeto = _contar(registros.map((r) => r.projeto));
    final porVoluntario = _contar(registros.map((r) => r.voluntario));
    final porTurno = _contar(
      registros.map((r) => rotuloDaCategoria(categoriaDoTurno(r.turno))),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Estatísticas')),
      body: registros.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.insights, size: 72, color: cores.outline),
                  const SizedBox(height: 12),
                  const Text('Cadastre registros para ver as estatísticas.'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    _Resumo(
                      valor: registros.length,
                      rotulo: 'Registros',
                      icone: Icons.badge_outlined,
                      cor: cores.primary,
                    ),
                    const SizedBox(width: 10),
                    _Resumo(
                      valor: porVoluntario.length,
                      rotulo: 'Voluntários',
                      icone: Icons.people_outline,
                      cor: cores.secondary,
                    ),
                    const SizedBox(width: 10),
                    _Resumo(
                      valor: porProjeto.length,
                      rotulo: 'Projetos',
                      icone: Icons.eco_outlined,
                      cor: cores.tertiary,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _Secao(
                  titulo: 'Registros por projeto',
                  icone: Icons.eco_outlined,
                  child: _Barras(dados: porProjeto, cor: cores.primary),
                ),
                _Secao(
                  titulo: 'Registros por turno',
                  icone: Icons.schedule,
                  child: _Barras(
                    dados: porTurno,
                    cor: cores.tertiary,
                    iconePara: (rotulo) => iconeDoTurno(rotulo),
                  ),
                ),
                _Secao(
                  titulo: 'Voluntários mais ativos',
                  icone: Icons.emoji_events_outlined,
                  child: Column(
                    children: [
                      for (final (i, e) in porVoluntario.take(5).indexed)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: AvatarVoluntario(nome: e.key, raio: 20),
                          title: Text(e.key),
                          trailing: Text(
                            e.value == 1 ? '1 registro' : '${e.value} registros',
                            style: TextStyle(color: cores.onSurfaceVariant),
                          ),
                          subtitle: i == 0 && porVoluntario.length > 1
                              ? const Text('🏅 Destaque')
                              : null,
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Resumo extends StatelessWidget {
  final int valor;
  final String rotulo;
  final IconData icone;
  final Color cor;

  const _Resumo({
    required this.valor,
    required this.rotulo,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: cor.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icone, color: cor),
              const SizedBox(height: 6),
              Text(
                '$valor',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
              Text(rotulo, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final Widget child;

  const _Secao({
    required this.titulo,
    required this.icone,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 20),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _Barras extends StatelessWidget {
  final List<MapEntry<String, int>> dados;
  final Color cor;
  final IconData Function(String rotulo)? iconePara;

  const _Barras({required this.dados, required this.cor, this.iconePara});

  @override
  Widget build(BuildContext context) {
    final maximo = dados.isEmpty ? 1 : dados.first.value;

    return Column(
      children: [
        for (final e in dados)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    if (iconePara != null) ...[
                      Icon(iconePara!(e.key), size: 16),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(e.key, overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      '${e.value}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: e.value / maximo),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, valor, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: valor,
                      minHeight: 10,
                      color: cor,
                      backgroundColor: cor.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
