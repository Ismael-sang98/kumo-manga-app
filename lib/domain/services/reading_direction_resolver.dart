import 'package:manga_app/domain/models/reader_settings.dart';

/// Préfixe des surcharges de sens de lecture par œuvre (`app_settings`).
const String readerDirectionMangaKeyPrefix = 'reader_direction_manga_';

String readerDirectionMangaKey(int mangaId) =>
    '$readerDirectionMangaKeyPrefix$mangaId';

/// Sens de lecture effectif d'une œuvre (`01_PRD.md`, Lecteur Auto-Format) :
/// 1. surcharge enregistrée pour ce manga (choix manuel dans le lecteur) ;
/// 2. Manhwa / Manhua (`KR`, `CN`, `TW` ou format dédié) → `webtoon` ;
/// 3. Manga japonais → sens paginé par défaut (`rtl` si le défaut global
///    est `webtoon`) ;
/// 4. sinon le réglage global.
ReadingDirection resolveReadingDirection({
  required ReadingDirection globalDefault,
  ReadingDirection? override,
  String? countryOfOrigin,
  String? format,
}) {
  if (override != null) return override;
  final isVerticalFormat =
      countryOfOrigin == 'KR' ||
      countryOfOrigin == 'CN' ||
      countryOfOrigin == 'TW' ||
      format == 'MANHWA' ||
      format == 'MANHUA';
  if (isVerticalFormat) return ReadingDirection.webtoon;
  if (countryOfOrigin == 'JP' && globalDefault == ReadingDirection.webtoon) {
    return ReadingDirection.rtl;
  }
  return globalDefault;
}
