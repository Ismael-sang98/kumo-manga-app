import 'dart:convert';
import 'dart:io';

import 'package:manga_app/models/download_manifest.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DownloadStorage {
  const DownloadStorage();

  bool get isSupported => true;

  Future<void> prepareChapter(String mangaId, String chapterId) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    await directory.create(recursive: true);
  }

  Future<void> writePage(
    String mangaId,
    String chapterId,
    int pageIndex,
    List<int> bytes,
  ) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    await directory.create(recursive: true);
    final temporary = File('${directory.path}/page_$pageIndex.part');
    final destination = File('${directory.path}/page_$pageIndex.img');
    await temporary.writeAsBytes(bytes, flush: true);
    if (await destination.exists()) await destination.delete();
    await temporary.rename(destination.path);
  }

  Future<String?> findPage(
    String mangaId,
    String chapterId,
    int pageIndex, {
    int? legacyIndex,
  }) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    final current = File('${directory.path}/page_$pageIndex.img');
    if (await current.exists()) return current.path;

    if (legacyIndex != null) {
      final documents = await getApplicationDocumentsDirectory();
      final legacy = File(
        '${documents.path}/downloads/$mangaId/$legacyIndex/page_$pageIndex.jpg',
      );
      if (await legacy.exists()) return legacy.path;
    }
    return null;
  }

  Future<void> writeManifest(DownloadManifest manifest) async {
    final directory = await _chapterDirectory(
      manifest.mangaId,
      manifest.chapterId,
    );
    await directory.create(recursive: true);
    final file = File('${directory.path}/manifest.json');
    await file.writeAsString(jsonEncode(manifest.toJson()));
  }

  Future<DownloadManifest?> readManifest(
    String mangaId,
    String chapterId,
  ) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    final file = File('${directory.path}/manifest.json');
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        final decoded = jsonDecode(content);
        if (decoded is Map<Object?, Object?>) {
          return DownloadManifest.fromJson(Map<String, dynamic>.from(decoded));
        }
        return null;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> deleteChapter(
    String mangaId,
    String chapterId, {
    int? legacyIndex,
  }) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    if (await directory.exists()) await directory.delete(recursive: true);

    if (legacyIndex != null) {
      final documents = await getApplicationDocumentsDirectory();
      final legacy = Directory(
        '${documents.path}/downloads/$mangaId/$legacyIndex',
      );
      if (await legacy.exists()) await legacy.delete(recursive: true);
    }
    await _cleanupEmptyMangaDirectory(mangaId);
  }

  Future<void> deleteAllForManga(String mangaId) async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(
      '${support.path}/downloads/${_safeSegment(mangaId)}',
    );
    if (await directory.exists()) await directory.delete(recursive: true);

    // Also delete legacy
    final documents = await getApplicationDocumentsDirectory();
    final legacy = Directory('${documents.path}/downloads/$mangaId');
    if (await legacy.exists()) await legacy.delete(recursive: true);
  }

  Future<void> deleteAllDownloads() async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}/downloads');
    if (await directory.exists()) await directory.delete(recursive: true);

    final documents = await getApplicationDocumentsDirectory();
    final legacy = Directory('${documents.path}/downloads');
    if (await legacy.exists()) await legacy.delete(recursive: true);
  }

  Future<int> getChapterSize(String mangaId, String chapterId) async {
    final directory = await _chapterDirectory(mangaId, chapterId);
    if (!await directory.exists()) return 0;
    int size = 0;
    await for (final entity in directory.list(
      recursive: false,
      followLinks: false,
    )) {
      if (entity is File) {
        size += await entity.length();
      }
    }
    return size;
  }

  Future<int> getMangaSize(String mangaId) async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(
      '${support.path}/downloads/${_safeSegment(mangaId)}',
    );
    if (!await directory.exists()) return 0;
    int size = 0;
    await for (final entity in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File) {
        size += await entity.length();
      }
    }
    return size;
  }

  Future<int> getTotalSize() async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}/downloads');
    if (!await directory.exists()) return 0;
    int size = 0;
    await for (final entity in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File) {
        size += await entity.length();
      }
    }
    return size;
  }

  Future<void> _cleanupEmptyMangaDirectory(String mangaId) async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(
      '${support.path}/downloads/${_safeSegment(mangaId)}',
    );
    if (await directory.exists()) {
      final entities = await directory.list().toList();
      if (entities.isEmpty) {
        await directory.delete();
      }
    }
  }

  Future<void> cleanOrphans() async {
    // Delete .part files older than 1 day
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}/downloads');
    if (!await directory.exists()) return;
    final now = DateTime.now();
    await for (final entity in directory.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is File && entity.path.endsWith('.part')) {
        final stat = await entity.stat();
        if (now.difference(stat.modified).inDays > 0) {
          await entity.delete();
        }
      }
    }
  }

  Future<Directory> _chapterDirectory(String mangaId, String chapterId) async {
    final support = await getApplicationSupportDirectory();
    final safeManga = _safeSegment(mangaId);
    final safeChapter = _safeSegment(chapterId);

    // Additional path traversal protection although base64 prevents it
    final mangaPath = p.basename(safeManga);
    final chapterPath = p.basename(safeChapter);

    return Directory('${support.path}/downloads/$mangaPath/$chapterPath');
  }

  String _safeSegment(String value) =>
      base64Url.encode(utf8.encode(value)).replaceAll('=', '');
}
