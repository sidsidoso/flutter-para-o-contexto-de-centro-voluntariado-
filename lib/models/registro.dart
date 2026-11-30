/// Representa um registro do centro de voluntariado.
///
/// Os três campos são textos obrigatórios: Voluntário, Projeto e Turno.
class Registro {
  final int id;
  final String voluntario;
  final String projeto;
  final String turno;

  const Registro({
    required this.id,
    required this.voluntario,
    required this.projeto,
    required this.turno,
  });

  /// Cria uma cópia do registro mantendo o mesmo [id].
  /// É usado na edição para alterar os dados sem gerar duplicata.
  Registro copyWith({String? voluntario, String? projeto, String? turno}) {
    return Registro(
      id: id,
      voluntario: voluntario ?? this.voluntario,
      projeto: projeto ?? this.projeto,
      turno: turno ?? this.turno,
    );
  }
}
