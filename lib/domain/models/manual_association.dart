class ManualAssociation {
  const ManualAssociation({
    required this.title,
    String? fichePath,
    String? cataloguePath,
    this.readerPath,
    this.language,
    this.sourceId = 'anime_sama',
    this.isUserConfirmed = true,
    this.matchScore = 1.0,
    this.updatedAt,
  }) : cataloguePath = cataloguePath ?? fichePath;

  final String title;
  final String? cataloguePath;
  final String? readerPath;
  final String? language;
  final String sourceId;
  final bool isUserConfirmed;
  final double matchScore;
  final DateTime? updatedAt;

  /// Legacy alias preserved for backward compatibility with existing screens.
  String? get fichePath => cataloguePath;

  ManualAssociation copyWith({
    String? title,
    String? cataloguePath,
    String? readerPath,
    String? language,
    String? sourceId,
    bool? isUserConfirmed,
    double? matchScore,
    DateTime? updatedAt,
  }) {
    return ManualAssociation(
      title: title ?? this.title,
      cataloguePath: cataloguePath ?? this.cataloguePath,
      readerPath: readerPath ?? this.readerPath,
      language: language ?? this.language,
      sourceId: sourceId ?? this.sourceId,
      isUserConfirmed: isUserConfirmed ?? this.isUserConfirmed,
      matchScore: matchScore ?? this.matchScore,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    if (cataloguePath != null) 'fichePath': cataloguePath,
    if (cataloguePath != null) 'cataloguePath': cataloguePath,
    if (readerPath != null) 'readerPath': readerPath,
    if (language != null) 'language': language,
    'sourceId': sourceId,
    'isUserConfirmed': isUserConfirmed,
    'matchScore': matchScore,
  };

  factory ManualAssociation.fromJson(Map<String, dynamic> json) {
    return ManualAssociation(
      title: json['title']?.toString() ?? '',
      cataloguePath:
          json['cataloguePath']?.toString() ?? json['fichePath']?.toString(),
      readerPath: json['readerPath']?.toString(),
      language: json['language']?.toString(),
      sourceId: json['sourceId']?.toString() ?? 'anime_sama',
      isUserConfirmed: json['isUserConfirmed'] as bool? ?? true,
      matchScore: (json['matchScore'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
