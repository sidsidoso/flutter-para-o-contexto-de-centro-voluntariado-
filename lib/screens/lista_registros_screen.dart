import 'dart:async';

import 'package:flutter/material.dart';

import '../models/registro.dart';
import '../utils/turnos.dart';
import '../widgets/avatar_voluntario.dart';
import '../widgets/etiqueta.dart';
import 'estatisticas_screen.dart';
import 'formulario_registro_screen.dart';

enum Ordenacao { maisRecentes, alfabetica }

enum _AcaoRegistro { editar, duplicar, excluir }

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
  String _busca = '';
  Ordenacao _ordenacao = Ordenacao.maisRecentes;
  bool _agruparPorProjeto = false;
  CategoriaTurno? _filtroTurno;

  /// Registro recém-salvo, destacado por alguns segundos na lista.
  int? _destacadoId;
  Timer? _timerDestaque;

  final _buscaController = TextEditingController();

  @override
  void dispose() {
    _timerDestaque?.cancel();
    _buscaController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Dados exibidos
  // ---------------------------------------------------------------------------

  /// Registros que aparecem na tela: filtrados (busca + turno) e ordenados.
  List<Registro> get _registrosVisiveis {
    final lista = _registros
        .where((r) => r.contem(_busca))
        .where((r) =>
            _filtroTurno == null || categoriaDoTurno(r.turno) == _filtroTurno)
        .toList();
    switch (_ordenacao) {
      case Ordenacao.maisRecentes:
        lista.sort((a, b) => b.id.compareTo(a.id));
      case Ordenacao.alfabetica:
        lista.sort((a, b) => a.voluntario
            .toLowerCase()
            .compareTo(b.voluntario.toLowerCase()));
    }
    return lista;
  }

  /// Monta a lista final: só registros, ou títulos de projeto + registros.
  List<Object> _montarItens(List<Registro> visiveis) {
    if (!_agruparPorProjeto) return visiveis;

    final grupos = <String, List<Registro>>{};
    final nomes = <String, String>{};
    for (final r in visiveis) {
      final chave = r.projeto.trim().toLowerCase();
      nomes.putIfAbsent(chave, () => r.projeto.trim());
      grupos.putIfAbsent(chave, () => []).add(r);
    }
    final chaves = grupos.keys.toList()..sort();

    return [
      for (final c in chaves) ...[
        _Grupo(nomes[c]!, grupos[c]!.length),
        ...grupos[c]!,
      ],
    ];
  }

  int get _totalProjetos =>
      _registros.map((r) => r.projeto.trim().toLowerCase()).toSet().length;

  int _contarTurno(CategoriaTurno c) =>
      _registros.where((r) => categoriaDoTurno(r.turno) == c).length;

  void _destacar(int id) {
    _timerDestaque?.cancel();
    setState(() => _destacadoId = id);
    _timerDestaque = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _destacadoId = null);
    });
  }

  // ---------------------------------------------------------------------------
  // CADASTRO
  // ---------------------------------------------------------------------------
  Future<void> _abrirCadastro({Registro? modelo}) async {
    final novo = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistroScreen(
          novoId: _proximoId,
          modelo: modelo,
          existentes: List.unmodifiable(_registros),
        ),
      ),
    );

    if (novo == null) return;

    setState(() {
      _registros.add(novo);
      _proximoId++;
    });
    _destacar(novo.id);
    _mostrarMensagem('Registro de "${novo.voluntario}" cadastrado.');
  }

  // ---------------------------------------------------------------------------
  // EDIÇÃO (substitui o registro na mesma posição, sem duplicar)
  // ---------------------------------------------------------------------------
  Future<void> _abrirEdicao(Registro registro) async {
    final editado = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistroScreen(
          registro: registro,
          existentes: List.unmodifiable(_registros),
        ),
      ),
    );

    if (editado == null) return;

    setState(() {
      final indice = _registros.indexWhere((r) => r.id == editado.id);
      if (indice != -1) {
        _registros[indice] = editado;
      }
    });
    _destacar(editado.id);
    _mostrarMensagem('Registro de "${editado.voluntario}" atualizado.');
  }

  // ---------------------------------------------------------------------------
  // EXCLUSÃO (com opção de desfazer)
  // ---------------------------------------------------------------------------
  void _excluir(Registro registro) {
    final posicao = _registros.indexWhere((r) => r.id == registro.id);
    if (posicao == -1) return;

    setState(() => _registros.removeAt(posicao));

    _mostrarMensagem(
      'Registro de "${registro.voluntario}" excluído.',
      acao: SnackBarAction(
        label: 'Desfazer',
        onPressed: () {
          setState(() {
            _registros.insert(posicao.clamp(0, _registros.length), registro);
          });
        },
      ),
    );
  }

  Future<void> _excluirTodos() async {
    if (_registros.isEmpty) return;

    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_sweep_outlined, size: 32),
        title: const Text('Excluir todos os registros?'),
        content: Text(
          '${_registros.length} registro(s) serão removidos da lista.',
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
            child: const Text('Excluir todos'),
          ),
        ],
      ),
    );

    if (confirmou != true) return;

    final copia = List<Registro>.from(_registros);
    setState(() => _registros.clear());
    _mostrarMensagem(
      'Todos os registros foram excluídos.',
      acao: SnackBarAction(
        label: 'Desfazer',
        onPressed: () => setState(() => _registros.addAll(copia)),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Menu ao segurar o card
  // ---------------------------------------------------------------------------
  Future<void> _abrirOpcoes(Registro registro) async {
    final acao = await showModalBottomSheet<_AcaoRegistro>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: AvatarVoluntario(nome: registro.voluntario, raio: 20),
              title: Text(
                registro.voluntario,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${registro.projeto} · ${registro.turno}'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () => Navigator.pop(ctx, _AcaoRegistro.editar),
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Duplicar'),
              subtitle: const Text('Abre um novo cadastro com estes dados'),
              onTap: () => Navigator.pop(ctx, _AcaoRegistro.duplicar),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline,
                  color: Theme.of(ctx).colorScheme.error),
              title: Text(
                'Excluir',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
              onTap: () => Navigator.pop(ctx, _AcaoRegistro.excluir),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    switch (acao) {
      case _AcaoRegistro.editar:
        _abrirEdicao(registro);
      case _AcaoRegistro.duplicar:
        _abrirCadastro(modelo: registro);
      case _AcaoRegistro.excluir:
        _excluir(registro);
      case null:
        break;
    }
  }

  void _mostrarMensagem(String texto, {SnackBarAction? acao}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          action: acao,
          duration: Duration(seconds: acao == null ? 2 : 4),
        ),
      );
  }

  void _menuSelecionado(String valor) {
    setState(() {
      switch (valor) {
        case 'recentes':
          _ordenacao = Ordenacao.maisRecentes;
        case 'az':
          _ordenacao = Ordenacao.alfabetica;
        case 'agrupar':
          _agruparPorProjeto = !_agruparPorProjeto;
      }
    });
    if (valor == 'excluirTodos') _excluirTodos();
  }

  // ---------------------------------------------------------------------------
  // INTERFACE
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final visiveis = _registrosVisiveis;
    final itens = _montarItens(visiveis);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Centro de Voluntariado'),
        actions: [
          IconButton(
            tooltip: 'Estatísticas',
            icon: const Icon(Icons.insights),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EstatisticasScreen(
                  registros: List.unmodifiable(_registros),
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opções',
            onSelected: _menuSelecionado,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'recentes',
                checked: _ordenacao == Ordenacao.maisRecentes,
                child: const Text('Mais recentes primeiro'),
              ),
              CheckedPopupMenuItem(
                value: 'az',
                checked: _ordenacao == Ordenacao.alfabetica,
                child: const Text('Ordem alfabética (A–Z)'),
              ),
              const PopupMenuDivider(),
              CheckedPopupMenuItem(
                value: 'agrupar',
                checked: _agruparPorProjeto,
                child: const Text('Agrupar por projeto'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'excluirTodos',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_sweep_outlined),
                  title: Text('Excluir todos'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _Cabecalho(
            totalRegistros: _registros.length,
            totalProjetos: _totalProjetos,
            buscaController: _buscaController,
            onBuscar: (texto) => setState(() => _busca = texto),
          ),
          _FiltrosTurno(
            selecionado: _filtroTurno,
            total: _registros.length,
            contar: _contarTurno,
            onSelecionar: (c) => setState(() => _filtroTurno = c),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _registros.isEmpty
                  ? const _MensagemCentral(
                      key: ValueKey('vazio'),
                      icone: Icons.groups_outlined,
                      titulo: 'Nenhum registro ainda',
                      texto:
                          'Toque em "Novo registro" para cadastrar um voluntário.',
                    )
                  : visiveis.isEmpty
                      ? const _MensagemCentral(
                          key: ValueKey('semResultado'),
                          icone: Icons.search_off,
                          titulo: 'Nenhum resultado',
                          texto: 'Tente outra busca ou outro filtro de turno.',
                        )
                      : ListView.builder(
                          key: const ValueKey('lista'),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: itens.length,
                          itemBuilder: (context, index) {
                            final item = itens[index];
                            if (item is _Grupo) {
                              return _TituloGrupo(grupo: item);
                            }
                            final registro = item as Registro;
                            return Dismissible(
                              key: ValueKey(registro.id),
                              direction: DismissDirection.endToStart,
                              background: const _FundoExclusao(),
                              onDismissed: (_) => _excluir(registro),
                              child: _CardRegistro(
                                registro: registro,
                                destacado: registro.id == _destacadoId,
                                onTap: () => _abrirEdicao(registro),
                                onLongPress: () => _abrirOpcoes(registro),
                                onExcluir: () => _excluir(registro),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirCadastro(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Novo registro'),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Widgets auxiliares
// -----------------------------------------------------------------------------

class _Grupo {
  final String nome;
  final int quantidade;
  const _Grupo(this.nome, this.quantidade);
}

class _TituloGrupo extends StatelessWidget {
  final _Grupo grupo;
  const _TituloGrupo({required this.grupo});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
      child: Row(
        children: [
          Icon(Icons.eco, size: 18, color: cores.primary),
          const SizedBox(width: 6),
          Text(
            grupo.nome,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: cores.primary,
              fontSize: 15,
            ),
          ),
          const SizedBox(width: 6),
          Text('(${grupo.quantidade})',
              style: TextStyle(color: cores.onSurfaceVariant)),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: cores.outlineVariant)),
        ],
      ),
    );
  }
}

class _FiltrosTurno extends StatelessWidget {
  final CategoriaTurno? selecionado;
  final int total;
  final int Function(CategoriaTurno) contar;
  final ValueChanged<CategoriaTurno?> onSelecionar;

  const _FiltrosTurno({
    required this.selecionado,
    required this.total,
    required this.contar,
    required this.onSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    final categorias = CategoriaTurno.values
        .where((c) => c != CategoriaTurno.outro || contar(c) > 0)
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          ChoiceChip(
            label: Text('Todos · $total'),
            selected: selecionado == null,
            onSelected: (_) => onSelecionar(null),
          ),
          for (final c in categorias) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(iconeDaCategoria(c), size: 18),
              label: Text('${rotuloDaCategoria(c)} · ${contar(c)}'),
              selected: selecionado == c,
              onSelected: (_) => onSelecionar(selecionado == c ? null : c),
            ),
          ],
        ],
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  final int totalRegistros;
  final int totalProjetos;
  final TextEditingController buscaController;
  final ValueChanged<String> onBuscar;

  const _Cabecalho({
    required this.totalRegistros,
    required this.totalProjetos,
    required this.buscaController,
    required this.onBuscar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final fundo = tema.appBarTheme.backgroundColor ?? cores.primary;
    final frente = tema.appBarTheme.foregroundColor ?? cores.onPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: frente.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.volunteer_activism, color: frente, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Gerencie quem ajuda,\nem qual projeto e em qual turno.',
                  style: TextStyle(
                    color: frente.withValues(alpha: 0.9),
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Indicador(
                  valor: totalRegistros,
                  rotulo: totalRegistros == 1 ? 'registro' : 'registros',
                  icone: Icons.badge_outlined,
                  cor: frente,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Indicador(
                  valor: totalProjetos,
                  rotulo: totalProjetos == 1 ? 'projeto' : 'projetos',
                  icone: Icons.eco_outlined,
                  cor: frente,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: buscaController,
            onChanged: onBuscar,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar por voluntário, projeto ou turno',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: buscaController,
                builder: (_, valor, __) => valor.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          buscaController.clear();
                          onBuscar('');
                        },
                      ),
              ),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Indicador extends StatelessWidget {
  final int valor;
  final String rotulo;
  final IconData icone;
  final Color cor;

  const _Indicador({
    required this.valor,
    required this.rotulo,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 22),
          const SizedBox(width: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(end: valor.toDouble()),
            duration: const Duration(milliseconds: 400),
            builder: (_, v, __) => Text(
              '${v.round()}',
              style: TextStyle(
                color: cor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              rotulo,
              style: TextStyle(color: cor.withValues(alpha: 0.85)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardRegistro extends StatelessWidget {
  final Registro registro;
  final bool destacado;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onExcluir;

  const _CardRegistro({
    required this.registro,
    required this.destacado,
    required this.onTap,
    required this.onLongPress,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: destacado ? cores.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
            child: Row(
              children: [
                Hero(
                  tag: 'avatar-${registro.id}',
                  child: AvatarVoluntario(nome: registro.voluntario),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Voluntário como título
                      Text(
                        registro.voluntario,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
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
                          Etiqueta(
                            icone: Icons.eco_outlined,
                            texto: registro.projeto,
                            fundo: cores.secondaryContainer,
                            frente: cores.onSecondaryContainer,
                          ),
                          Etiqueta(
                            icone: iconeDoTurno(registro.turno),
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
                Icon(Icons.chevron_right, color: cores.outline),
              ],
            ),
          ),
        ),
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Excluir',
              style: TextStyle(
                  color: cores.onErrorContainer, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Icon(Icons.delete, color: cores.onErrorContainer),
        ],
      ),
    );
  }
}

class _MensagemCentral extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;

  const _MensagemCentral({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 72, color: cores.outline),
            const SizedBox(height: 16),
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
