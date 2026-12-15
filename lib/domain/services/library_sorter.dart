import 'dart:math' as math;

import 'package:manga_app/models/library_entry.dart';

enum LibrarySortBy {
  lastRead('Dernière lecture'),
  lastUpdated('Dernière mise à jour'),
  alphabeticalAsc('Titre A-Z'),
  alphabeticalDesc('Titre Z-A'),
  progress('Progression'),
  score('Score'),
  dateAdded("Date d'ajout"),
  downloadSize('Taille téléchargée');

  final String label;
  const LibrarySortBy(this.label);
}

/// Pure domain sorter implementing all 8 real [LibrarySortBy] criteria
/// with deterministic tie-breaking.
class LibrarySorter {
  const LibrarySorter._();

  static List<LibraryEntry> sort(
    Iterable<LibraryEntry> entries,
    LibrarySortBy sortBy,
  ) {
    final sorted = List<LibraryEntry>.of(entries);
    sorted.sort((a, b) => _compare(a, b, sortBy));
    return sorted;
  }

  static int _compare(LibraryEntry a, LibraryEntry b, LibrarySortBy sortBy) {
    final primary = switch (sortBy) {
      LibrarySortBy.lastRead => _compareDateDesc(a.lastReadAt, b.lastReadAt),
      LibrarySortBy.lastUpdated => _compareDateDesc(
        a.lastUpdatedAt ?? a.lastReadAt ?? a.addedAt,
        b.lastUpdatedAt ?? b.lastReadAt ?? b.addedAt,
      ),
      LibrarySortBy.alphabeticalAsc =>
        a.manga.titleRomaji.toLowerCase().compareTo(
          b.manga.titleRomaji.toLowerCase(),
        ),
      LibrarySortBy.alphabeticalDesc =>
        b.manga.titleRomaji.toLowerCase().compareTo(
          a.manga.titleRomaji.toLowerCase(),
        ),
      LibrarySortBy.progress => _effectiveProgress(
        b,
      ).compareTo(_effectiveProgress(a)),
      LibrarySortBy.score => (b.manga.averageScore ?? -1).compareTo(
        a.manga.averageScore ?? -1,
      ),
      LibrarySortBy.dateAdded => _compareDateDesc(a.addedAt, b.addedAt),
      LibrarySortBy.downloadSize => b.downloadedBytes.compareTo(
        a.downloadedBytes,
      ),
    };
    if (primary != 0) return primary;

    final titleTie = a.manga.titleRomaji.toLowerCase().compareTo(
      b.manga.titleRomaji.toLowerCase(),
    );
    if (titleTie != 0) return titleTie;
    return a.manga.id.compareTo(b.manga.id);
  }

  static int _compareDateDesc(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  static double _effectiveProgress(LibraryEntry entry) {
    final local = _parseProgress(entry.localProgressLabel);
    final remote = entry.anilistProgress?.toDouble();
    if (local != null && remote != null) {
      return math.max(local, remote);
    }
    return local ?? remote ?? -1.0;
  }

  static double? _parseProgress(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final normalized = raw.trim().replaceFirst(',', '.');
    final direct = double.tryParse(normalized);
    if (direct != null) return direct;
    final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(normalized);
    return match == null ? null : double.tryParse(match.group(0)!);
  }
}
