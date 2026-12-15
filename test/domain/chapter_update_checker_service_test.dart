import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/data/repositories/library_repository.dart';
import 'package:manga_app/domain/services/chapter_update_checker_service.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';

import '../fixtures/fake_adapters.dart';
import '../fixtures/test_database.dart';

AnilistManga _manga(int id, String title) => AnilistManga(
  id: id,
  titleRomaji: title,
  coverUrl: '',
  bannerUrl: '',
  description: '',
  genres: const <String>[],
  format: 'MANGA',
  status: 'RELEASING',
);

MangaChapter _ch(String id) => MangaChapter(
  id: id,
  title: 'Chapitre $id',
  sourceIndex: 0,
  pageUrls: const <Uri>[],
  headers: const <String, String>{},
);

void main() {
  group('ChapterUpdateCheckerService', () {
    test(
      'détecte un nouveau chapitre, évite les fausses alertes sur réordonnancement et respecte notificationsEnabled=false',
      () async {
        final db = createInMemoryDatabase();
        final libraryRepo = LibraryRepository(db);
        final notifications = FakeLocalNotificationAdapter();
        final recordedDelays = <Duration>[];

        await libraryRepo.addFavorite(
          _manga(1, 'One Piece'),
          notificationsEnabled: true,
        );
        await libraryRepo.addFavorite(
          _manga(2, 'Muted Manga'),
          notificationsEnabled: false,
        );
        await libraryRepo.addFavorite(
          _manga(3, 'Failing Source Manga'),
          notificationsEnabled: true,
        );

        var phase = 0;
        final checker = ChapterUpdateCheckerService(
          database: db,
          notificationAdapter: notifications,
          requestInterval: const Duration(seconds: 2),
          delayCallback: (d) async => recordedDelays.add(d),
          chaptersFetcher: (manga) async {
            if (manga.id == 3) {
              throw Exception('Source timeout');
            }
            if (phase == 0) {
              return (
                sourceId: 'anime_sama',
                chapters: <MangaChapter>[_ch('100'), _ch('101')],
              );
            }
            if (phase == 1) {
              // Same chapters in reversed order -> ZERO false alert.
              return (
                sourceId: 'anime_sama',
                chapters: <MangaChapter>[_ch('101'), _ch('100')],
              );
            }
            // Genuine new chapter 102!
            return (
              sourceId: 'anime_sama',
              chapters: <MangaChapter>[_ch('102'), _ch('101'), _ch('100')],
            );
          },
        );

        // 1. Baseline check: 2 watched mangas (1 & 3; 2 is muted).
        final run0 = await checker.checkForUpdates();
        expect(run0.checkedCount, 1);
        expect(run0.failedCount, 1); // manga 3 error isolated!
        expect(run0.updates, isEmpty);
        expect(notifications.shownBatches, isEmpty);
        expect(recordedDelays, const <Duration>[Duration(seconds: 2)]);

        // 2. Reordering check -> zero false alert.
        phase = 1;
        final run1 = await checker.checkForUpdates();
        expect(run1.updates, isEmpty);
        expect(notifications.shownBatches, isEmpty);

        // 3. Genuine new chapter 102 -> 1 notification dispatched!
        phase = 2;
        final run2 = await checker.checkForUpdates();
        expect(run2.updates.length, 1);
        expect(run2.updates.single.mangaId, 1);
        expect(run2.updates.single.newChaptersCount, 1);
        expect(run2.updates.single.latestChapterLabel, 'Chapitre 102');
        expect(notifications.shownBatches.length, 1);
      },
    );
  });
}
