import 'package:html/parser.dart' as html_parser;

class AnilistManga {
  final int id;
  final String titleRomaji;
  final String? titleEnglish;

  final String? titleNative;
  final String coverUrl;
  final String bannerUrl;
  final String description;
  final List<String> genres;
  final int? averageScore;
  // Phase B: enriched fields
  final String?
  status; // FINISHED, RELEASING, NOT_YET_RELEASED, CANCELLED, HIATUS
  final int? chapters; // total chapters if known
  final int? startYear;
  final String? format; // MANGA, MANHWA, MANHUA, ONE_SHOT, NOVEL
  final List<String> synonyms;
  final String? countryOfOrigin;

  const AnilistManga({
    required this.id,
    required this.titleRomaji,
    this.titleEnglish,
    this.titleNative,
    required this.coverUrl,
    required this.bannerUrl,
    required this.description,
    required this.genres,
    this.averageScore,
    this.status,
    this.chapters,
    this.startYear,
    this.format,
    this.synonyms = const <String>[],
    this.countryOfOrigin,
  });

  factory AnilistManga.fromJson(Map<String, dynamic> json) {
    final title = json['title'] is Map<String, dynamic>
        ? json['title'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final coverImage = json['coverImage'] is Map<String, dynamic>
        ? json['coverImage'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final genresList = json['genres'] as List<dynamic>? ?? [];
    final synonymsList = json['synonyms'] as List<dynamic>? ?? [];
    final startDate = json['startDate'] as Map<String, dynamic>?;

    return AnilistManga(
      id: _readInt(json['id']) ?? 0,
      titleRomaji: title['romaji']?.toString() ?? 'Titre inconnu',
      titleEnglish: title['english']?.toString(),
      titleNative: title['native']?.toString(),
      coverUrl:
          (coverImage['extraLarge'] ?? coverImage['large'])?.toString() ?? '',
      bannerUrl: json['bannerImage']?.toString() ?? '',
      description: _cleanDescription(
        json['description']?.toString() ?? 'Aucune description disponible.',
      ),
      genres: genresList.map((e) => e.toString()).toList(),
      averageScore: _readInt(json['averageScore']),
      status: json['status']?.toString(),
      chapters: _readInt(json['chapters']),
      startYear: _readInt(startDate?['year']),
      format: json['format']?.toString(),
      synonyms: synonymsList
          .where((e) => e != null)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      countryOfOrigin: json['countryOfOrigin']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleRomaji': titleRomaji,
      'titleEnglish': titleEnglish,
      'titleNative': titleNative,
      'coverUrl': coverUrl,
      'bannerUrl': bannerUrl,
      'description': description,
      'genres': genres,
      'averageScore': averageScore,
      'status': status,
      'chapters': chapters,
      'startYear': startYear,
      'format': format,
      'synonyms': synonyms,
      'countryOfOrigin': countryOfOrigin,
    };
  }

  factory AnilistManga.fromLocalJson(Map<String, dynamic> json) {
    return AnilistManga(
      id: _readInt(json['id']) ?? 0,
      titleRomaji: json['titleRomaji']?.toString() ?? 'Titre inconnu',
      titleEnglish: json['titleEnglish']?.toString(),
      titleNative: json['titleNative']?.toString(),
      coverUrl: json['coverUrl']?.toString() ?? '',
      bannerUrl: json['bannerUrl']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      genres: switch (json['genres']) {
        final List<Object?> items => items.map((e) => e.toString()).toList(),
        _ => <String>[],
      },
      averageScore: _readInt(json['averageScore']),
      status: json['status']?.toString(),
      chapters: _readInt(json['chapters']),
      startYear: _readInt(json['startYear']),
      format: json['format']?.toString(),
      synonyms: switch (json['synonyms']) {
        final List<Object?> items =>
          items
              .where((e) => e != null)
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false),
        _ => const <String>[],
      },
      countryOfOrigin: json['countryOfOrigin']?.toString(),
    );
  }

  static String _cleanDescription(String htmlString) {
    return (html_parser
                .parseFragment(
                  htmlString.replaceAll(RegExp(r'<br\s*/?>'), '\n'),
                )
                .text ??
            '')
        .trim();
  }

  static int? _readInt(Object? value) => switch (value) {
    int number => number,
    num number => number.toInt(),
    String text => int.tryParse(text),
    _ => null,
  };

  String get bestTitle => titleEnglish ?? titleRomaji;

  /// All title variants to try for source matching (ordered and deduplicated).
  List<String> get titleVariants {
    final seen = <String>{};
    final variants = <String>[];
    void addVariant(String? raw) {
      final trimmed = raw?.trim();
      if (trimmed == null || trimmed.isEmpty) return;
      if (seen.add(trimmed.toLowerCase())) {
        variants.add(trimmed);
      }
    }

    addVariant(titleEnglish);
    addVariant(titleRomaji);
    for (final synonym in synonyms) {
      addVariant(synonym);
    }
    addVariant(titleNative);
    return List<String>.unmodifiable(variants);
  }

  String get statusLabel => switch (status) {
    'FINISHED' => 'Terminé',
    'RELEASING' => 'En cours',
    'NOT_YET_RELEASED' => 'Pas encore sorti',
    'CANCELLED' => 'Annulé',
    'HIATUS' => 'En pause',
    _ => '',
  };

  String get formatLabel => switch (format) {
    'MANGA' => 'Manga',
    'MANHWA' => 'Manhwa',
    'MANHUA' => 'Manhua',
    'ONE_SHOT' => 'One-shot',
    'NOVEL' => 'Light Novel',
    'OEL' => 'OEL',
    _ => '',
  };
}
