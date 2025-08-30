// bin/dart_biblioteca_livia.dart
//
// Programa principal (CLI) da Biblioteca Virtual.
// Fornece um menu interativo via terminal para:
// - Listar livros (com ordenação)
// - Buscar por parte do título
// - Cadastrar novo livro
// - Remover por ID
// - Remover por título
// - Atualizar livro existente
//
// Este arquivo faz a **orquestração** e **entrada/saída** (console) usando as
// classes de domínio definidas em `lib/biblioteca.dart`.

import 'dart:io';
import '../lib/biblioteca.dart';

/// Lê uma linha do console exibindo [msg] como prompt e
/// retorna o texto **sem** quebras de linha nas pontas.
///
/// Retorna string vazia (`''`) se o usuário apenas pressionar Enter.
String prompt(String msg) {
  stdout.write(msg);
  return stdin.readLineSync()?.trim() ?? '';
}

/// Faz uma “pausa” aguardando Enter do usuário.
void pause() {
  stdout.write('\n[Enter] para continuar...');
  stdin.readLineSync();
}

/// Exibe um mini-menu de gêneros e retorna o [Genre] escolhido.
///
/// Caso o usuário informe algo inválido, retorna [Genre.other].
Genre escolherGenero() {
  print('''
Escolha o gênero:
 1) fiction
 2) nonFiction
 3) sciFi
 4) fantasy
 5) biography
 6) education
 7) technology
 8) poetry
 9) other (padrão)
''');
  final op = int.tryParse(prompt('Opção: ')) ?? 9;
  switch (op) {
    case 1:
      return Genre.fiction;
    case 2:
      return Genre.nonFiction;
    case 3:
      return Genre.sciFi;
    case 4:
      return Genre.fantasy;
    case 5:
      return Genre.biography;
    case 6:
      return Genre.education;
    case 7:
      return Genre.technology;
    case 8:
      return Genre.poetry;
    default:
      return Genre.other;
  }
}

/// Gera um novo ID no formato `'BK-001'`, `'BK-002'`, ...
///
/// A função varre os IDs existentes na [Library] informada e
/// calcula o próximo número disponível.
String gerarNovoId(Library bib) {
  int maxNum = 0;
  for (final id in bib.catalog.keys) {
    final m = RegExp(r'(\d+)$').firstMatch(id);
    if (m != null) {
      final n = int.tryParse(m.group(1)!) ?? 0;
      if (n > maxNum) maxNum = n;
    }
  }
  final next = maxNum + 1;
  return 'BK-${next.toString().padLeft(3, '0')}';
}

/// Insere no catálogo os 7 livros da saga Harry Potter (edições Rocco).
void semearHarryPotter(Library b) {
  const autora = Author(name: 'J. K. Rowling');
  final hp = <Book>[
    const Book(
        id: 'HP-001',
        title: 'Harry Potter e a Pedra Filosofal',
        author: autora,
        year: 2000,
        genre: Genre.fantasy,
        isbn: '9788532511010'),
    const Book(
        id: 'HP-002',
        title: 'Harry Potter e a Câmara Secreta',
        author: autora,
        year: 2000,
        genre: Genre.fantasy,
        isbn: '9788532511669'),
    const Book(
        id: 'HP-003',
        title: 'Harry Potter e o Prisioneiro de Azkaban',
        author: autora,
        year: 2000,
        genre: Genre.fantasy,
        isbn: '9788532512062'),
    const Book(
        id: 'HP-004',
        title: 'Harry Potter e o Cálice de Fogo',
        author: autora,
        year: 2001,
        genre: Genre.fantasy,
        isbn: '9788532512529'),
    const Book(
        id: 'HP-005',
        title: 'Harry Potter e a Ordem da Fênix',
        author: autora,
        year: 2003,
        genre: Genre.fantasy,
        isbn: '9788532516220'),
    const Book(
        id: 'HP-006',
        title: 'Harry Potter e o Enigma do Príncipe',
        author: autora,
        year: 2005,
        genre: Genre.fantasy,
        isbn: '9788532519474'),
    const Book(
        id: 'HP-007',
        title: 'Harry Potter e as Relíquias da Morte',
        author: autora,
        year: 2007,
        genre: Genre.fantasy,
        isbn: '9788532523112'),
  ];
  for (final b0 in hp) {
    b.addBook(b0);
  }
}

/// Exibe o catálogo no console com opções de ordenação.
void listar(Library bib) {
  print('''
Ordenar por:
 1) (sem ordenação)
 2) title
 3) author
 4) year
 5) genre
''');
  final op = int.tryParse(prompt('Opção: ')) ?? 1;
  final order = switch (op) {
    2 => 'title',
    3 => 'author',
    4 => 'year',
    5 => 'genre',
    _ => null
  };
  final asc = (prompt('Ascendente? (s/N): ').toLowerCase() == 's');
  print('\n${bib.prettyPrint(orderBy: order, ascending: asc)}');
}

/// Busca por parte do título e imprime os resultados.
void buscar(Library bib) {
  final q = prompt('Buscar por parte do título: ');
  final achados = bib.searchByTitle(q);
  if (achados.isEmpty) {
    print('Nenhum livro encontrado para "$q".');
  } else {
    print('\n— Resultados —');
    for (final b in achados) {
      print(b);
    }
  }
}

/// Coleta dados pelo console e cadastra um novo livro (ou atualiza um existente).
void cadastrar(Library bib) {
  final idCustom = prompt('ID (vazio = gerar automaticamente): ');
  final id = idCustom.isEmpty ? gerarNovoId(bib) : idCustom;

  final titulo = prompt('Título: ');
  final autorNome = prompt('Autor (nome): ');
  final autorEmail = prompt('Autor (email, opcional): ');
  final ano = int.tryParse(prompt('Ano (opcional): '));
  final genero = escolherGenero();
  final isbn = prompt('ISBN (opcional): ');

  final ok = bib.addBook(Book(
    id: id,
    title: titulo,
    author:
        Author(name: autorNome, email: autorEmail.isEmpty ? null : autorEmail),
    year: ano,
    genre: genero,
    isbn: isbn.isEmpty ? null : isbn,
  ));

  print(
      ok ? 'Livro cadastrado (id: $id).' : 'Livro atualizado (id já existia).');
}

/// Remove um livro pelo **ID**.
void removerPorId(Library bib) {
  final id = prompt('ID para remover: ');
  final out = bib.removeById(id);
  print(out == null ? 'Nenhum livro com id $id.' : 'Removido: $out');
}

/// Remove **todos** os livros cujo título **corresponda exatamente** ao texto.
void removerPorTitulo(Library bib) {
  final t = prompt('Título exato para remover: ');
  final n = bib.removeByTitle(t);
  print('Removidos: $n');
}

/// Atualiza dados de um livro existente preservando campos não informados.
void atualizar(Library bib) {
  final id = prompt('ID para atualizar: ');
  final atual = bib.catalog[id];
  if (atual == null) {
    print('Nenhum livro com id $id.');
    return;
  }
  print('Atual: $atual');
  final novoTitulo = prompt('Novo título (vazio = manter): ');
  final novoAnoStr = prompt('Novo ano (vazio = manter): ');
  final novoAno = novoAnoStr.isEmpty ? atual.year : int.tryParse(novoAnoStr);
  final trocarGenero = prompt('Trocar gênero? (s/N): ').toLowerCase() == 's';
  final novoGenero = trocarGenero ? escolherGenero() : atual.genre;
  final novoIsbn = prompt('Novo ISBN (vazio = manter): ');

  // Estratégia simples: remove e insere a cópia alterada.
  bib.removeById(id);
  bib.addBook(atual.copyWith(
    title: novoTitulo.isEmpty ? null : novoTitulo,
    year: novoAno,
    genre: novoGenero,
    isbn: novoIsbn.isEmpty ? null : novoIsbn,
  ));
  print('Livro atualizado.');
}

/// Apenas imprime o menu principal.
void menu() {
  print('''
============ Biblioteca Virtual ============

1) Listar livros
2) Buscar por título
3) Cadastrar livro
4) Remover por ID
5) Remover por título
6) Atualizar livro
7) Sair
''');
}

/// Ponto de entrada da aplicação (CLI).
///
/// Inicializa a biblioteca com a coleção Harry Potter e
/// roda o loop principal de interação com o usuário.
void main() {
  final bib = Library();
  semearHarryPotter(bib); // catálogo inicial

  while (true) {
    menu();
    final op = prompt('Escolha: ');
    switch (op) {
      case '1':
        listar(bib);
        pause();
        break;
      case '2':
        buscar(bib);
        pause();
        break;
      case '3':
        cadastrar(bib);
        pause();
        break;
      case '4':
        removerPorId(bib);
        pause();
        break;
      case '5':
        removerPorTitulo(bib);
        pause();
        break;
      case '6':
        atualizar(bib);
        pause();
        break;
      case '7':
        print('Saindo...');
        return;
      default:
        print('Opção inválida.');
        pause();
    }
    stdout.writeln();
  }
}
