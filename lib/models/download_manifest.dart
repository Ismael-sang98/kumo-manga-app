enum ManifestStatus { completed, incomplete, failed }

class DownloadManifest {
  final String mangaId;
  final String chapterId;
  final String title;
  final int expectedPages;
  final int presentPages;
  final int totalSize;
  final DateTime downloadDate;
  final ManifestStatus status;
  final int version;

  const DownloadManifest({
    required this.mangaId,
    required this.chapterId,
    required this.title,
    required this.expectedPages,
    required this.presentPages,
    required this.totalSize,
    required this.downloadDate,
    required this.status,
    this.version = 1,
  });

  Map<String, dynamic> toJson() => {
    'mangaId': mangaId,
    'chapterId': chapterId,
    'title': title,
    'expectedPages': expectedPages,
    'presentPages': presentPages,
    'totalSize': totalSize,
    'downloadDate': downloadDate.toIso8601String(),
    'status': status.index,
    'version': version,
  };

  factory DownloadManifest.fromJson(Map<String, dynamic> json) {
    return DownloadManifest(
      mangaId: json['mangaId'] as String,
      chapterId: json['chapterId'] as String,
      title: json['title'] as String,
      expectedPages: json['expectedPages'] as int? ?? 0,
      presentPages: json['presentPages'] as int? ?? 0,
      totalSize: json['totalSize'] as int? ?? 0,
      downloadDate: json['downloadDate'] is String
          ? DateTime.parse(json['downloadDate'] as String)
          : DateTime.now(),
      status: ManifestStatus.values[json['status'] as int? ?? 0],
      version: json['version'] as int? ?? 1,
    );
  }
}
