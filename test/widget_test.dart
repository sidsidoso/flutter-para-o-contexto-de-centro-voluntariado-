import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:centro_voluntariado/main.dart';

void main() {
  testWidgets('Exibe o registro de exemplo na lista', (tester) async {
    await tester.pumpWidget(const CentroVoluntariadoApp());

    expect(find.text('Ivo'), findsOneWidget);
    expect(find.text('Plantio'), findsOneWidget);
    expect(find.text('Manhã'), findsOneWidget);
  });

  testWidgets('Não salva campos vazios ou só com espaços', (tester) async {
    await tester.pumpWidget(const CentroVoluntariadoApp());

    await tester.tap(find.text('Novo registro'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o campo Voluntário.'), findsOneWidget);
    expect(find.text('Informe o campo Projeto.'), findsOneWidget);
    expect(find.text('Informe o campo Turno.'), findsOneWidget);
  });

  testWidgets('Cadastra, edita sem duplicar, exclui e desfaz',
      (tester) async {
    await tester.pumpWidget(const CentroVoluntariadoApp());

    // Cadastro
    await tester.tap(find.text('Novo registro'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Ana');
    await tester.enterText(find.byType(TextFormField).at(1), 'Doação');
    await tester.enterText(find.byType(TextFormField).at(2), 'Tarde');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Ivo'), findsOneWidget);

    // Edição
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Ana Paula');
    await tester.ensureVisible(find.text('Salvar alterações'));
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Paula'), findsOneWidget);
    expect(find.text('Ana'), findsNothing);

    // Busca
    await tester.enterText(find.byType(TextField).first, 'plantio');
    await tester.pumpAndSettle();
    expect(find.text('Ivo'), findsOneWidget);
    expect(find.text('Ana Paula'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Exclusão (Ana Paula é a mais recente, aparece primeiro)
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('Ana Paula'), findsNothing);

    // Desfazer
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Paula'), findsOneWidget);
  });

  testWidgets('Abre a tela de estatísticas', (tester) async {
    await tester.pumpWidget(const CentroVoluntariadoApp());

    await tester.tap(find.byIcon(Icons.insights));
    await tester.pumpAndSettle();

    expect(find.text('Estatísticas'), findsOneWidget);
    expect(find.text('Registros por projeto'), findsOneWidget);
    expect(find.text('Plantio'), findsOneWidget);
  });

  testWidgets('Filtra por turno', (tester) async {
    await tester.pumpWidget(const CentroVoluntariadoApp());

    await tester.tap(find.text('Noite · 0'));
    await tester.pumpAndSettle();
    expect(find.text('Ivo'), findsNothing);
    expect(find.text('Nenhum resultado'), findsOneWidget);

    await tester.tap(find.text('Todos · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Ivo'), findsOneWidget);
  });
}
