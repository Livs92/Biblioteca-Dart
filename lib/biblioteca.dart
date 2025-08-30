// lib/biblioteca.dart
//
// Estruturas da Biblioteca Virtual (sem entrada/saída):
// - Genre: enum de gêneros literários
// - Author: autor de um livro
// - Book: modelo de livro (imutável)
// - Library: catálogo em memória com operações de CRUD e listagem
//
// Observação: este arquivo **não** acessa console/dados externos.
// A interação com o usuário fica no arquivo `bin/...` (programa principal).

import 'dart:collection';

/// Gêneros literários disponíveis para classificação dos livros.
///
/// Dica: se nenhum item servir, use [Genre.other].
enum Genre {
  fiction,
  nonFiction,
  sciFi,
  fantasy,
  biography,
  education,
  technology,
  poetry,
  other,
}

/// Representa um autor.
///
/// Mantém apenas o nome obrigatório e um e-mail opcional.
/// Dois [Author]s são considerados iguais quando `name` e `email` coincidem.
class Author {
  /// Nome completo do autor.
  final String name;

  /// E-mail opcional (apenas informativo).
  final String? email;

  const Author({required this.name, this.email});

  @override
  String toString() => email == null ? name : '$name <$email>';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Author &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          email == other.email;

  @override
  int get hashCode => Object.hash(name, email);
}

/// Modelo imutável de livro.
///
/// - [id] é único no catálogo.
/// - [title] e [author] são obrigatórios.
/// - [year], [genre] e [isbn] são opcionais.
class Book {
  /// Identificador único (ex.: "HP-001" ou "BK-010").
  final String id;

  /// Título do livro.
  final String title;

  /// Autor do livro.
  final Author author;

  /// Ano de publicação (opcional).
  final int? year;

  /// Gênero do livro (padrão: [Genre.other]).
  final Genre genre;

  /// Código ISBN (opcional).
  final String? isbn;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.year,
    this.genre = Genre.other,
    this.isbn,
  });

  /// Retorna uma cópia do livro alterando apenas os campos informados.
  Book copyWith({
    String? id,
    String? title,
    Author? author,
    int? year,
    Genre? genre,
    String? isbn,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      genre: genre ?? this.genre,
      isbn: isbn ?? this.isbn,
    );
  }

  @override
  String toString() {
    final g = genre.name;
    final y = year != null ? year.toString() : 's/ano';
    final i = isbn ?? 's/ISBN';
    return '[$id] "$title" — ${author.toString()} • $g • $y • $i';
  }

  /// Dois livros são iguais se compartilham o mesmo [id].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book && runtimeType == other.runtimeType && id == other.id);

  @override
  int get hashCode => id.hashCode;
}

/// Catálogo em memória da Biblioteca Virtual.
///
/// Usa [LinkedHashMap] internamente para **preservar a ordem de inserção**.
/// Expõe operações de cadastro, remoção, busca e listagem.
class Library {
  final LinkedHashMap<String, Book> _catalog = LinkedHashMap();

  /// Quantidade total de livros no catálogo.
  int get length => _catalog.length;

  /// Visão somente-leitura do catálogo, se precisar expor para leitura.
  UnmodifiableMapView<String, Book> get catalog =>
      UnmodifiableMapView(_catalog);

  /// Cadastra **ou atualiza** um livro.
  ///
  /// Se o `id` ainda **não** existir, insere e retorna `true`.
  /// Se o `id` **já** existir, substitui o registro e retorna `false` (update).
  bool addBook(Book book) {
    final existed = _catalog.containsKey(book.id);
    _catalog[book.id] = book;
    return !existed;
  }

  /// Remove um livro pelo [id].
  ///
  /// Retorna o [Book] removido, ou `null` se não encontrado.
  Book? removeById(String id) => _catalog.remove(id);

  /// Remove livros cujo título **bate exatamente** (case-insensitive).
  ///
  /// Retorna o número de itens removidos.
  int removeByTitle(String title) {
    final toRemove = _catalog.values.where(
      (b) => b.title.toLowerCase().trim() == title.toLowerCase().trim(),
    );
    var count = 0;
    for (final b in toRemove.toList()) {
      _catalog.remove(b.id);
      count++;
    }
    return count;
  }

  /// Remove livros que satisfaçam o [predicate] informado.
  ///
  /// Ex.: `removeWhere((b) => b.author.name == 'Autor X')`
  /// Retorna a quantidade removida.
  int removeWhere(bool Function(Book) predicate) {
    final ids = _catalog.values.where(predicate).map((b) => b.id).toList();
    for (final id in ids) {
      _catalog.remove(id);
    }
    return ids.length;
  }

  /// Retorna a lista de livros, podendo **ordenar** por:
  /// `'title'`, `'author'`, `'year'` ou `'genre'`.
  ///
  /// Se [orderBy] for `null` mantém a ordem de inserção.
  /// Use [ascending] para crescente/decrescente (padrão: crescente).
  List<Book> listBooks({String? orderBy, bool ascending = true}) {
    final books = _catalog.values.toList();

    int comp<T extends Comparable>(T a, T b) =>
        ascending ? a.compareTo(b) : b.compareTo(a);

    switch (orderBy) {
      case 'title':
        books
            .sort((a, b) => comp(a.title.toLowerCase(), b.title.toLowerCase()));
        break;
      case 'author':
        books.sort((a, b) =>
            comp(a.author.name.toLowerCase(), b.author.name.toLowerCase()));
        break;
      case 'year':
        books.sort((a, b) => comp(a.year ?? -999999, b.year ?? -999999));
        break;
      case 'genre':
        books.sort((a, b) => comp(a.genre.index, b.genre.index));
        break;
      default:
        // mantém ordem de inserção
        break;
    }
    return books;
  }

  /// Busca simples por **parte do título** (case-insensitive).
  List<Book> searchByTitle(String query) {
    final q = query.toLowerCase().trim();
    return _catalog.values
        .where((b) => b.title.toLowerCase().contains(q))
        .toList();
  }

  /// Retorna uma representação amigável do catálogo (multi-linha).
  String prettyPrint({String? orderBy, bool ascending = true}) {
    if (_catalog.isEmpty) return 'Biblioteca vazia.';
    final lines = <String>['— Catálogo da Biblioteca —'];
    final items = listBooks(orderBy: orderBy, ascending: ascending);
    for (final b in items) {
      lines.add(b.toString());
    }
    lines.add('Total: ${items.length}');
    return lines.join('\n');
  }
}
