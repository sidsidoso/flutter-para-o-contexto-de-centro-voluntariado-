# 🤝 Centro de Voluntariado — App Flutter

> **PUC Goiás · Escola Politécnica e de Artes**
> **CMP2304 – Tecnologia de Construção de Software I**
> Exercícios do tipo AED | 26 – Centro de voluntariado · Questão única (10,0 pontos)

---

## 📋 Enunciado da questão

Desenvolva um aplicativo Flutter para o contexto de **centro de voluntariado**, permitindo gerenciar registros localmente. Cada registro deverá conter três campos de texto obrigatórios: **Voluntário**, **Projeto** e **Turno**.

1. **Listagem:** apresente os registros em uma lista, exibindo Voluntário como título e os outros dois campos como informações complementares.
2. **Cadastro:** disponibilize um botão para abrir uma tela de formulário com os três campos e salvar um novo registro.
3. **Edição:** ao selecionar um registro, abra o formulário preenchido e permita alterar os dados sem criar uma duplicata.
4. **Exclusão:** disponibilize uma ação para remover o registro selecionado da lista.
5. **Validação:** impeça o salvamento de campos vazios ou contendo apenas espaços. Atualize a lista imediatamente após cada operação.

Exemplo de registro para teste: **Voluntário:** Ivo; **Projeto:** Plantio; **Turno:** Manhã.

Use uma lista em memória, `StatefulWidget`, `setState` e navegação entre telas. Não é necessário banco de dados, API REST, autenticação ou persistência após fechar o aplicativo.

**Pontuação:** interface 1,0 · cadastro 2,0 · listagem 2,0 · edição 2,0 · exclusão 2,0 · validação e atualização 1,0.

---

## ✅ Como cada requisito foi atendido

| Requisito | Onde está | Como foi feito |
|---|---|---|
| **Interface** | `lib/main.dart` e telas | Material 3 com tema verde e **modo escuro automático**, cabeçalho com indicadores (nº de registros e de projetos), cards arredondados, avatar colorido com a inicial do voluntário, ícone do turno (☀️ manhã/tarde, 🌙 noite) e telas de lista vazia / sem resultado. |
| **Listagem** | `lista_registros_screen.dart` | `ListView.builder` com um card por registro: **Voluntário** em destaque como título; **Projeto** e **Turno** como etiquetas complementares. Tem **busca** por qualquer campo e **ordenação** (mais recentes ou A–Z). |
| **Cadastro** | `FloatingActionButton` “Novo registro” → `formulario_registro_screen.dart` | Abre o formulário com `Navigator.push`; ao salvar, o novo `Registro` volta para a lista e é adicionado com `setState`. Atalhos de turno (Manhã / Tarde / Noite) e de projetos já usados preenchem o campo de texto com um toque. |
| **Edição** | Toque no card | Abre o mesmo formulário já preenchido. O registro é devolvido com o **mesmo `id`** (`copyWith`) e substitui o item na mesma posição — **sem duplicar**. Se sair com alterações não salvas, o app pergunta antes de descartar. |
| **Exclusão** | Ícone 🗑️ no card **ou** deslizar o card para a esquerda | Remove o item com `setState` e mostra um `SnackBar` com o botão **Desfazer**, que devolve o registro à mesma posição. |
| **Validação e atualização** | `validator` dos `TextFormField` | `valor.trim().isEmpty` bloqueia campos vazios ou só com espaços (mínimo de 2 letras). Os textos são salvos sem espaços extras. Se já existir um registro com os mesmos três dados, o app avisa antes de salvar. Toda operação chama `setState`, então a lista atualiza na hora. |

O app já abre com o registro de exemplo do enunciado (**Ivo · Plantio · Manhã**).

### ✨ Recursos extras

- 🔎 **Busca** instantânea e **filtro por turno** (Manhã / Tarde / Noite) com contadores.
- 🗂️ **Agrupar por projeto** e ordenar por mais recentes ou A–Z (menu ⋮).
- 📊 **Tela de estatísticas**: registros por projeto, por turno e voluntários mais ativos, com barras animadas.
- 👆 **Segurar o card** abre um menu com Editar, Duplicar e Excluir.
- 👀 **Pré-visualização ao vivo** no formulário, mostrando como o registro vai ficar na lista.
- ↩️ **Desfazer** exclusão (de um registro ou de todos).
- ✨ Animações: avatar que "voa" da lista para o formulário (Hero), destaque do registro recém-salvo e contadores animados.
- 🌙 Modo escuro automático.

---

## 🗂️ Estrutura do projeto

```
├── lib/
│   ├── main.dart                              # App, tema e tela inicial
│   ├── models/
│   │   └── registro.dart                      # Modelo: id, voluntário, projeto, turno
│   ├── screens/
│   │   ├── lista_registros_screen.dart        # Listagem, busca, filtros e exclusão
│   │   ├── formulario_registro_screen.dart    # Cadastro e edição com validação
│   │   └── estatisticas_screen.dart           # Resumo e gráficos de barras
│   ├── utils/
│   │   └── turnos.dart                        # Interpreta o texto do turno (ícone/filtro)
│   └── widgets/
│       ├── avatar_voluntario.dart             # Avatar colorido com a inicial
│       └── etiqueta.dart                      # Etiqueta de projeto/turno
├── test/
│   └── widget_test.dart                       # Testes de listagem, validação e CRUD
├── analysis_options.yaml
└── pubspec.yaml
```

---

## 🧠 Conceitos utilizados

- **Lista em memória:** `List<Registro>` dentro do `State` da tela principal.
- **StatefulWidget + setState:** toda alteração na lista redesenha a interface na hora.
- **Navegação entre telas:** `Navigator.push` / `Navigator.pop` devolvendo o registro preenchido.
- **Form + TextFormField + GlobalKey<FormState>:** validação dos três campos obrigatórios.
- **Reaproveitamento de tela:** um único formulário para cadastro e edição.

---

## ▶️ Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x instalado.

```bash
git clone https://github.com/sidsidoso/flutter-para-o-contexto-de-centro-voluntariado-.git
cd flutter-para-o-contexto-de-centro-voluntariado-

# gera as pastas de plataforma (android, ios, web...) sem alterar o código em lib/
flutter create . --project-name centro_voluntariado

flutter pub get
flutter run
```

Para rodar os testes:

```bash
flutter test
```

---

## 🧪 Roteiro rápido de teste

1. Abra o app e veja o registro **Ivo · Plantio · Manhã** na lista.
2. Toque em **Novo registro**, tente salvar com os campos vazios ou só com espaços → aparecem as mensagens de erro.
3. Preencha os três campos e toque em **Cadastrar** → o registro aparece na lista e o contador aumenta.
4. Toque no registro, altere o nome e toque em **Salvar alterações** → o item é atualizado no mesmo lugar, sem duplicar.
5. Digite na busca (ex.: “plantio”) → a lista filtra na hora.
6. Toque no ícone 🗑️ (ou deslize o card para a esquerda) → o registro sai da lista; toque em **Desfazer** para trazê-lo de volta.
