class SearchQuery {
  final String where;
  final List<String> arguments;

  const SearchQuery(this.where, this.arguments);

  static SearchQuery? contains(String query, List<String> columns) {
    final term=query.trim();
    if(term.isEmpty || columns.isEmpty) return null;
    final validColumn=RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
    if(columns.any((column)=>!validColumn.hasMatch(column))) {
      throw ArgumentError('Search columns must be trusted SQL identifiers.');
    }
    final clause=columns.map((column)=>'$column LIKE ?').join(' OR ');
    return SearchQuery('($clause)',List<String>.filled(columns.length,'%$term%'));
  }
}
