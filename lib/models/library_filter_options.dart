class LibraryFilterOptions {
  final String searchQuery;

  const LibraryFilterOptions({
    this.searchQuery = '',
  });

  LibraryFilterOptions copyWith({
    String? searchQuery,
  }) {
    return LibraryFilterOptions(
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
