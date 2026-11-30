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

  /// Verifica se o registro contém o [termo] em qualquer um dos campos
  /// (sem diferenciar maiúsculas de minúsculas). Usado na busca.
  bool contem(String termo) {
    final t = termo.trim().toLowerCase();
    if (t.isEmpty) return true;
    return voluntario.toLowerCase().contains(t) ||
        projeto.toLowerCase().contains(t) ||
        turno.toLowerCase().contains(t);
  }

  /// Dois registros são "iguais" quando os três campos coincidem,
  /// ignorando maiúsculas/minúsculas e espaços nas pontas.
  bool mesmosDados(String v, String p, String t) {
    String n(String s) => s.trim().toLowerCase();
    return n(voluntario) == n(v) && n(projeto) == n(p) && n(turno) == n(t);
  }
}
