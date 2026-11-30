import 'package:flutter/material.dart';

import '../models/registro.dart';
import 'formulario_registro_screen.dart';

/// Tela principal: lista os registros guardados em memória.
class ListaRegistrosScreen extends StatefulWidget {
  const ListaRegistrosScreen({super.key});

  @override
  State<ListaRegistrosScreen> createState() => _ListaRegistrosScreenState();
}

class _ListaRegistrosScreenState extends State<ListaRegistrosScreen> {
  /// Lista em memória (não há banco de dados nem persistência).
  final List<Registro> _registros = [
    const Registro(id: 1, voluntario: 'Ivo', projeto: 'Plantio', turno: 'Manhã'),
  ];

  int _proximoId = 2;

  // ---------------------------------------------------------------------------
  // CADASTRO
  // ---------------------------------------------------------------------------
  Future<void> _abrirCadastro() async {
    final novo = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistroScreen(novoId: _proximoId),
      ),
    );

    if (novo == null) return;

    setState(() {
      _registros.add(novo);
      _proximoId++;
    });
    _mostrarMensagem('Registro de "${novo.voluntario}" cadastrado.');
  }

  // ---------------------------------------------------------------------------
  // EDIÇÃO (substitui o registro na mesma posição, sem duplicar)
  // ---------------------------------------------------------------------------
  Future<void> _abrirEdicao(Registro registro) async {
    final editado = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistroScreen(registro: registro),
      ),
    );

    if (editado == null) return;

    setState(() {
      final indice = _registros.indexWhere((r) => r.id == editado.id);
      if (indice != -1) {
        _registros[indice] = editado;
      }
    });
    _mostrarMensagem('Registro de "${editado.voluntario}" atualizado.');
  }

  // ---------------------------------------------------------------------------
  // EXCLUSÃO
  // ---------------------------------------------------------------------------
  Future<void> _confirmarExclusao(Registro registro) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline, size: 32),
        title: const Text('Excluir registro?'),
        content: Text(
          'O registro de "${registro.voluntario}" no projeto '
          '"${registro.projeto}" será removido da lista.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou == true) {
      _excluir(registro);
    }
  }

  void _excluir(Registro registro) {
    setState(() {
      _registros.removeWhere((r) => r.id == registro.id);
    });
    _mostrarMensagem('Registro de "${registro.voluntario}" excluído.');
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ---------------------------------------------------------------------------
  // INTERFACE
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Centro de Voluntariado'),
      ),
      body: Column(
        children: [
          _Cabecalho(total: _registros.length),
          Expanded(
            child: _registros.isEmpty
                ? const _ListaVazia()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: _registros.length,
                    itemBuilder: (context, index) {
                      final registro = _registros[index];
                      return Dismissible(
                        key: ValueKey(registro.id),
                        direction: DismissDirection.endToStart,
                        background: const _FundoExclusao(),
                        confirmDismiss: (_) async {
                          await _confirmarExclusao(registro);
                          return false; // a lista já é atualizada via setState
                        },
                        child: _CardRegistro(
                          registro: registro,
                          onTap: () => _abrirEdicao(registro),
                          onExcluir: () => _confirmarExclusao(registro),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCadastro,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Novo registro'),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Widgets auxiliares
// -----------------------------------------------------------------------------

class _Cabecalho extends StatelessWidget {
  final int total;

  const _Cabecalho({required this.total});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      decoration: BoxDecoration(
        color: cores.primary,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cores.onPrimary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.volunteer_activism,
                color: cores.onPrimary, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registros de voluntários',
                  style: TextStyle(
                    color: cores.onPrimary.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  total == 1 ? '1 registro' : '$total registros',
                  style: TextStyle(
                    color: cores.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardRegistro extends StatelessWidget {
  final Registro registro;
  final VoidCallback onTap;
  final VoidCallback onExcluir;

  const _CardRegistro({
    required this.registro,
    required this.onTap,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final inicial = registro.voluntario.trim().isNotEmpty
        ? registro.voluntario.trim()[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: cores.primaryContainer,
                foregroundColor: cores.onPrimaryContainer,
                child: Text(
                  inicial,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Voluntário como título
                    Text(
                      registro.voluntario,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Projeto e Turno como informações complementares
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Etiqueta(
                          icone: Icons.eco_outlined,
                          texto: registro.projeto,
                          fundo: cores.secondaryContainer,
                          frente: cores.onSecondaryContainer,
                        ),
                        _Etiqueta(
                          icone: Icons.schedule,
                          texto: registro.turno,
                          fundo: cores.tertiaryContainer,
                          frente: cores.onTertiaryContainer,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Excluir',
                icon: Icon(Icons.delete_outline, color: cores.error),
                onPressed: onExcluir,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Color fundo;
  final Color frente;

  const _Etiqueta({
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
          Text(texto, style: TextStyle(color: frente, fontSize: 13)),
        ],
      ),
    );
  }
}

class _FundoExclusao extends StatelessWidget {
  const _FundoExclusao();

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(Icons.delete, color: cores.onErrorContainer),
    );
  }
}

class _ListaVazia extends StatelessWidget {
  const _ListaVazia();

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_outlined, size: 72, color: cores.outline),
            const SizedBox(height: 16),
            Text(
              'Nenhum registro ainda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Toque em "Novo registro" para cadastrar um voluntário.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
