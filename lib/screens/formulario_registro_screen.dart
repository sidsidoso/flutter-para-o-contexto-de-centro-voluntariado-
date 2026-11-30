import 'package:flutter/material.dart';

import '../models/registro.dart';
import '../utils/turnos.dart';
import '../widgets/avatar_voluntario.dart';
import '../widgets/etiqueta.dart';

/// Tela de formulário usada tanto para CADASTRO quanto para EDIÇÃO.
///
/// - Cadastro: recebe [novoId] e devolve um novo [Registro].
/// - Edição: recebe [registro] já preenchido e devolve uma cópia alterada
///   com o MESMO id (assim a lista substitui, sem criar duplicata).
class FormularioRegistroScreen extends StatefulWidget {
  final Registro? registro;
  final int? novoId;

  /// Registro usado só para pré-preencher um NOVO cadastro (opção "Duplicar").
  final Registro? modelo;

  /// Registros já cadastrados, usados para avisar sobre dados repetidos.
  final List<Registro> existentes;

  const FormularioRegistroScreen({
    super.key,
    this.registro,
    this.novoId,
    this.modelo,
    this.existentes = const [],
  }) : assert(registro != null || novoId != null);

  @override
  State<FormularioRegistroScreen> createState() =>
      _FormularioRegistroScreenState();
}

class _FormularioRegistroScreenState extends State<FormularioRegistroScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _voluntarioController;
  late final TextEditingController _projetoController;
  late final TextEditingController _turnoController;

  static const _sugestoesTurno = ['Manhã', 'Tarde', 'Noite'];

  bool get _editando => widget.registro != null;

  /// Dados iniciais do formulário (edição ou duplicação).
  Registro? get _inicial => widget.registro ?? widget.modelo;

  @override
  void initState() {
    super.initState();
    _voluntarioController =
        TextEditingController(text: _inicial?.voluntario ?? '');
    _projetoController = TextEditingController(text: _inicial?.projeto ?? '');
    _turnoController = TextEditingController(text: _inicial?.turno ?? '');

    // Redesenha a pré-visualização a cada letra digitada.
    for (final c in [
      _voluntarioController,
      _projetoController,
      _turnoController,
    ]) {
      c.addListener(_atualizarPreview);
    }
  }

  void _atualizarPreview() => setState(() {});

  @override
  void dispose() {
    _voluntarioController.dispose();
    _projetoController.dispose();
    _turnoController.dispose();
    super.dispose();
  }

  /// Indica se o usuário mudou algo em relação ao estado inicial.
  bool get _temAlteracoes {
    final r = _inicial;
    return _voluntarioController.text != (r?.voluntario ?? '') ||
        _projetoController.text != (r?.projeto ?? '') ||
        _turnoController.text != (r?.turno ?? '');
  }

  /// VALIDAÇÃO: impede campos vazios ou contendo apenas espaços.
  String? _validarObrigatorio(String? valor, String nomeCampo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe o campo $nomeCampo.';
    }
    if (valor.trim().length < 2) {
      return '$nomeCampo deve ter pelo menos 2 letras.';
    }
    return null;
  }

  /// Sugestões de projeto a partir dos registros já existentes.
  List<String> get _projetosConhecidos {
    final vistos = <String>{};
    final lista = <String>[];
    for (final r in widget.existentes) {
      final chave = r.projeto.trim().toLowerCase();
      if (vistos.add(chave)) lista.add(r.projeto.trim());
    }
    return lista;
  }

  Future<void> _salvar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final voluntario = _voluntarioController.text.trim();
    final projeto = _projetoController.text.trim();
    final turno = _turnoController.text.trim();

    // Aviso amigável se já houver outro registro com os mesmos dados.
    final repetido = widget.existentes.any((r) =>
        r.id != widget.registro?.id &&
        r.mesmosDados(voluntario, projeto, turno));

    if (repetido) {
      final continuar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.content_copy, size: 30),
          title: const Text('Registro repetido'),
          content: Text(
            'Já existe "$voluntario" no projeto "$projeto" no turno '
            '"$turno". Deseja salvar mesmo assim?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Revisar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Salvar mesmo assim'),
            ),
          ],
        ),
      );
      if (continuar != true || !mounted) return;
    }

    final resultado = _editando
        ? widget.registro!.copyWith(
            voluntario: voluntario,
            projeto: projeto,
            turno: turno,
          )
        : Registro(
            id: widget.novoId!,
            voluntario: voluntario,
            projeto: projeto,
            turno: turno,
          );

    Navigator.pop(context, resultado);
  }

  /// Pergunta antes de sair se houver alterações não salvas.
  Future<void> _tentarSair() async {
    if (!_temAlteracoes) {
      Navigator.pop(context);
      return;
    }
    final descartar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('Os dados digitados não serão salvos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continuar editando'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (descartar == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final projetos = _projetosConhecidos;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tentarSair();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Voltar',
            icon: const Icon(Icons.arrow_back),
            onPressed: _tentarSair,
          ),
          title: Text(_editando ? 'Editar registro' : 'Novo registro'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _PreVisualizacao(
                  heroTag: _editando ? 'avatar-${widget.registro!.id}' : null,
                  voluntario: _voluntarioController.text,
                  projeto: _projetoController.text,
                  turno: _turnoController.text,
                  dica: _editando
                      ? 'Altere os dados e toque em salvar.'
                      : widget.modelo != null
                          ? 'Cópia de um registro: ajuste o que precisar.'
                          : 'Preencha os três campos para cadastrar.',
                ),
                const SizedBox(height: 28),

                // Voluntário
                TextFormField(
                  controller: _voluntarioController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Voluntário *',
                    hintText: 'Ex.: Ivo',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => _validarObrigatorio(v, 'Voluntário'),
                ),
                const SizedBox(height: 8),

                // Projeto
                TextFormField(
                  controller: _projetoController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Projeto *',
                    hintText: 'Ex.: Plantio',
                    prefixIcon: Icon(Icons.eco_outlined),
                  ),
                  validator: (v) => _validarObrigatorio(v, 'Projeto'),
                ),
                if (projetos.isNotEmpty)
                  _Sugestoes(
                    titulo: 'Projetos já cadastrados',
                    opcoes: projetos,
                    controller: _projetoController,
                    onEscolher: () {},
                  ),
                const SizedBox(height: 16),

                // Turno (continua sendo campo de texto; os chips só preenchem)
                TextFormField(
                  controller: _turnoController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 30,
                  onFieldSubmitted: (_) => _salvar(),
                  decoration: const InputDecoration(
                    labelText: 'Turno *',
                    hintText: 'Ex.: Manhã',
                    prefixIcon: Icon(Icons.schedule),
                  ),
                  validator: (v) => _validarObrigatorio(v, 'Turno'),
                ),
                _Sugestoes(
                  titulo: 'Atalhos',
                  opcoes: _sugestoesTurno,
                  controller: _turnoController,
                  onEscolher: () {},
                ),

                const SizedBox(height: 12),
                Text(
                  '* Campos obrigatórios',
                  style:
                      TextStyle(color: cores.onSurfaceVariant, fontSize: 12),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _salvar,
                    icon: const Icon(Icons.check),
                    label: Text(
                      _editando ? 'Salvar alterações' : 'Cadastrar',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: _tentarSair,
                    child: const Text('Cancelar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Linha de chips que preenchem um campo de texto com um toque.
class _Sugestoes extends StatelessWidget {
  final String titulo;
  final List<String> opcoes;
  final TextEditingController controller;
  final VoidCallback onEscolher;

  const _Sugestoes({
    required this.titulo,
    required this.opcoes,
    required this.controller,
    required this.onEscolher,
  });

  @override
  Widget build(BuildContext context) {
    final atual = controller.text.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final opcao in opcoes)
              ChoiceChip(
                label: Text(opcao),
                selected: atual == opcao.toLowerCase(),
                onSelected: (_) {
                  controller.text = opcao;
                  onEscolher();
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Cartão que mostra, enquanto o usuário digita, como o registro
/// vai aparecer na lista.
class _PreVisualizacao extends StatelessWidget {
  final String? heroTag;
  final String voluntario;
  final String projeto;
  final String turno;
  final String dica;

  const _PreVisualizacao({
    required this.heroTag,
    required this.voluntario,
    required this.projeto,
    required this.turno,
    required this.dica,
  });

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final avatar = AvatarVoluntario(nome: voluntario, raio: 30);
    final nome = voluntario.trim();

    return Card(
      elevation: 0,
      color: cores.primaryContainer.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.visibility_outlined,
                    size: 16, color: cores.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  'Pré-visualização',
                  style: TextStyle(
                    fontSize: 12,
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                heroTag != null ? Hero(tag: heroTag!, child: avatar) : avatar,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nome.isEmpty ? 'Nome do voluntário' : nome,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: nome.isEmpty ? cores.outline : null,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Etiqueta(
                            icone: Icons.eco_outlined,
                            texto: projeto.trim().isEmpty
                                ? 'Projeto'
                                : projeto.trim(),
                            fundo: cores.secondaryContainer,
                            frente: cores.onSecondaryContainer,
                          ),
                          Etiqueta(
                            icone: iconeDoTurno(turno),
                            texto: turno.trim().isEmpty ? 'Turno' : turno.trim(),
                            fundo: cores.tertiaryContainer,
                            frente: cores.onTertiaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(dica, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
