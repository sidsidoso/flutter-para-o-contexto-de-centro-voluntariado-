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

  const FormularioRegistroScreen({super.key, this.registro, this.novoId})
      : assert(registro != null || novoId != null);

  @override
  State<FormularioRegistroScreen> createState() =>
      _FormularioRegistroScreenState();
}

class _FormularioRegistroScreenState extends State<FormularioRegistroScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _voluntarioController;
  late final TextEditingController _projetoController;
  late final TextEditingController _turnoController;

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

  /// VALIDAÇÃO: impede campos vazios ou contendo apenas espaços.
  String? _validarObrigatorio(String? valor, String nomeCampo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe o campo $nomeCampo.';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final voluntario = _voluntarioController.text.trim();
    final projeto = _projetoController.text.trim();
    final turno = _turnoController.text.trim();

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

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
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
              TextFormField(
                controller: _voluntarioController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Voluntário *',
                  hintText: 'Ex.: Ivo',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => _validarObrigatorio(v, 'Voluntário'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _projetoController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Projeto *',
                  hintText: 'Ex.: Plantio',
                  prefixIcon: Icon(Icons.eco_outlined),
                ),
                validator: (v) => _validarObrigatorio(v, 'Projeto'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _turnoController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _salvar(),
                decoration: const InputDecoration(
                  labelText: 'Turno *',
                  hintText: 'Ex.: Manhã',
                  prefixIcon: Icon(Icons.schedule),
                ),
                validator: (v) => _validarObrigatorio(v, 'Turno'),
              ),
              const SizedBox(height: 8),
              Text(
                '* Campos obrigatórios',
                style: TextStyle(color: cores.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 28),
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
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
