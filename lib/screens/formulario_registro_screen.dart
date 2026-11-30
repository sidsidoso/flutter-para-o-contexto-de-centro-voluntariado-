import 'package:flutter/material.dart';

import '../models/registro.dart';

/// Tela de formulário usada tanto para CADASTRO quanto para EDIÇÃO.
///
/// - Cadastro: recebe [novoId] e devolve um novo [Registro].
/// - Edição: recebe [registro] já preenchido e devolve uma cópia alterada
///   com o MESMO id (assim a lista substitui, sem criar duplicata).
class FormularioRegistroScreen extends StatefulWidget {
  final Registro? registro;
  final int? novoId;

  /// Registros já cadastrados, usados para avisar sobre dados repetidos.
  final List<Registro> existentes;

  const FormularioRegistroScreen({
    super.key,
    this.registro,
    this.novoId,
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

  @override
  void initState() {
    super.initState();
    _voluntarioController =
        TextEditingController(text: widget.registro?.voluntario ?? '');
    _projetoController =
        TextEditingController(text: widget.registro?.projeto ?? '');
    _turnoController =
        TextEditingController(text: widget.registro?.turno ?? '');
  }

  @override
  void dispose() {
    _voluntarioController.dispose();
    _projetoController.dispose();
    _turnoController.dispose();
    super.dispose();
  }

  /// Indica se o usuário mudou algo em relação ao estado inicial.
  bool get _temAlteracoes {
    final r = widget.registro;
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
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: cores.primaryContainer,
                      child: Icon(
                        _editando ? Icons.edit_note : Icons.person_add_alt_1,
                        color: cores.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        _editando
                            ? 'Altere os dados e toque em salvar.'
                            : 'Preencha os três campos para cadastrar.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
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
                    onEscolher: () => setState(() {}),
                  ),
                const SizedBox(height: 16),

                // Turno (continua sendo campo de texto; os chips só preenchem)
                TextFormField(
                  controller: _turnoController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 30,
                  onChanged: (_) => setState(() {}),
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
                  onEscolher: () => setState(() {}),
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
