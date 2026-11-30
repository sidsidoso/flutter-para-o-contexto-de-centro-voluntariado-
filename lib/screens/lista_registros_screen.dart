import 'package:flutter/material.dart';

import '../models/registro.dart';
import 'formulario_registro_screen.dart';

enum Ordenacao { maisRecentes, alfabetica }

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
  final _buscaController = TextEditingController();

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  /// Registros que aparecem na tela, já filtrados pela busca e ordenados.
  List<Registro> get _registrosVisiveis {
    final lista = _registros.where((r) => r.contem(_busca)).toList();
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

  int get _totalProjetos =>
      _registros.map((r) => r.projeto.trim().toLowerCase()).toSet().length;

  // ---------------------------------------------------------------------------
  // CADASTRO
  // ---------------------------------------------------------------------------
  Future<void> _abrirCadastro() async {
    final novo = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioRegistroScreen(
          novoId: _proximoId,
          existentes: List.unmodifiable(_registros),
        ),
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

  // ---------------------------------------------------------------------------
  // INTERFACE
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final visiveis = _registrosVisiveis;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Centro de Voluntariado'),
        actions: [
          PopupMenuButton<Ordenacao>(
            tooltip: 'Ordenar',
            icon: const Icon(Icons.sort),
            initialValue: _ordenacao,
            onSelected: (o) => setState(() => _ordenacao = o),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: Ordenacao.maisRecentes,
                child: Text('Mais recentes primeiro'),
              ),
              PopupMenuItem(
                value: Ordenacao.alfabetica,
                child: Text('Ordem alfabética (A–Z)'),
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
          Expanded(
            child: _registros.isEmpty
                ? const _MensagemCentral(
                    icone: Icons.groups_outlined,
                    titulo: 'Nenhum registro ainda',
                    texto:
                        'Toque em "Novo registro" para cadastrar um voluntário.',
                  )
                : visiveis.isEmpty
                    ? _MensagemCentral(
                        icone: Icons.search_off,
                        titulo: 'Nenhum resultado',
                        texto: 'Nada encontrado para "$_busca".',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: visiveis.length,
                        itemBuilder: (context, index) {
                          final registro = visiveis[index];
                          return Dismissible(
                            key: ValueKey(registro.id),
                            direction: DismissDirection.endToStart,
                            background: const _FundoExclusao(),
                            onDismissed: (_) => _excluir(registro),
                            child: _CardRegistro(
                              registro: registro,
                              onTap: () => _abrirEdicao(registro),
                              onExcluir: () => _excluir(registro),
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
          Text(
            '$valor',
            style: TextStyle(
              color: cor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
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
  final VoidCallback onTap;
  final VoidCallback onExcluir;

  const _CardRegistro({
    required this.registro,
    required this.onTap,
    required this.onExcluir,
  });

  /// Paleta de cores para os avatares (cada voluntário ganha sempre a mesma cor).
  static const _coresAvatar = [
    Color(0xFF2E7D5B),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFFF4511E),
    Color(0xFF00897B),
    Color(0xFFC0CA33),
    Color(0xFF6D4C41),
    Color(0xFFD81B60),
  ];

  static IconData iconeDoTurno(String turno) {
    final t = turno.toLowerCase();
    if (t.contains('manh')) return Icons.wb_twilight;
    if (t.contains('tard')) return Icons.wb_sunny_outlined;
    if (t.contains('noit')) return Icons.nights_stay_outlined;
    return Icons.schedule;
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final nome = registro.voluntario.trim();
    final inicial = nome.isNotEmpty ? nome[0].toUpperCase() : '?';
    final corAvatar =
        _coresAvatar[nome.toLowerCase().hashCode.abs() % _coresAvatar.length];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: corAvatar,
                foregroundColor: Colors.white,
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
