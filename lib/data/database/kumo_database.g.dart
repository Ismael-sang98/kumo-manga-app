// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kumo_database.dart';

// ignore_for_file: type=lint
class $MangasTable extends Mangas with TableInfo<$MangasTable, MangaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MangasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleRomajiMeta = const VerificationMeta(
    'titleRomaji',
  );
  @override
  late final GeneratedColumn<String> titleRomaji = GeneratedColumn<String>(
    'title_romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnglishMeta = const VerificationMeta(
    'titleEnglish',
  );
  @override
  late final GeneratedColumn<String> titleEnglish = GeneratedColumn<String>(
    'title_english',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleNativeMeta = const VerificationMeta(
    'titleNative',
  );
  @override
  late final GeneratedColumn<String> titleNative = GeneratedColumn<String>(
    'title_native',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _synonymsJsonMeta = const VerificationMeta(
    'synonymsJson',
  );
  @override
  late final GeneratedColumn<String> synonymsJson = GeneratedColumn<String>(
    'synonyms_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bannerUrlMeta = const VerificationMeta(
    'bannerUrl',
  );
  @override
  late final GeneratedColumn<String> bannerUrl = GeneratedColumn<String>(
    'banner_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _genresJsonMeta = const VerificationMeta(
    'genresJson',
  );
  @override
  late final GeneratedColumn<String> genresJson = GeneratedColumn<String>(
    'genres_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _averageScoreMeta = const VerificationMeta(
    'averageScore',
  );
  @override
  late final GeneratedColumn<int> averageScore = GeneratedColumn<int>(
    'average_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chaptersCountMeta = const VerificationMeta(
    'chaptersCount',
  );
  @override
  late final GeneratedColumn<int> chaptersCount = GeneratedColumn<int>(
    'chapters_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startYearMeta = const VerificationMeta(
    'startYear',
  );
  @override
  late final GeneratedColumn<int> startYear = GeneratedColumn<int>(
    'start_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryOfOriginMeta = const VerificationMeta(
    'countryOfOrigin',
  );
  @override
  late final GeneratedColumn<String> countryOfOrigin = GeneratedColumn<String>(
    'country_of_origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    titleRomaji,
    titleEnglish,
    titleNative,
    synonymsJson,
    coverUrl,
    bannerUrl,
    description,
    genresJson,
    averageScore,
    status,
    chaptersCount,
    startYear,
    format,
    countryOfOrigin,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mangas';
  @override
  VerificationContext validateIntegrity(
    Insertable<MangaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('title_romaji')) {
      context.handle(
        _titleRomajiMeta,
        titleRomaji.isAcceptableOrUnknown(
          data['title_romaji']!,
          _titleRomajiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleRomajiMeta);
    }
    if (data.containsKey('title_english')) {
      context.handle(
        _titleEnglishMeta,
        titleEnglish.isAcceptableOrUnknown(
          data['title_english']!,
          _titleEnglishMeta,
        ),
      );
    }
    if (data.containsKey('title_native')) {
      context.handle(
        _titleNativeMeta,
        titleNative.isAcceptableOrUnknown(
          data['title_native']!,
          _titleNativeMeta,
        ),
      );
    }
    if (data.containsKey('synonyms_json')) {
      context.handle(
        _synonymsJsonMeta,
        synonymsJson.isAcceptableOrUnknown(
          data['synonyms_json']!,
          _synonymsJsonMeta,
        ),
      );
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('banner_url')) {
      context.handle(
        _bannerUrlMeta,
        bannerUrl.isAcceptableOrUnknown(data['banner_url']!, _bannerUrlMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('genres_json')) {
      context.handle(
        _genresJsonMeta,
        genresJson.isAcceptableOrUnknown(data['genres_json']!, _genresJsonMeta),
      );
    }
    if (data.containsKey('average_score')) {
      context.handle(
        _averageScoreMeta,
        averageScore.isAcceptableOrUnknown(
          data['average_score']!,
          _averageScoreMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('chapters_count')) {
      context.handle(
        _chaptersCountMeta,
        chaptersCount.isAcceptableOrUnknown(
          data['chapters_count']!,
          _chaptersCountMeta,
        ),
      );
    }
    if (data.containsKey('start_year')) {
      context.handle(
        _startYearMeta,
        startYear.isAcceptableOrUnknown(data['start_year']!, _startYearMeta),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('country_of_origin')) {
      context.handle(
        _countryOfOriginMeta,
        countryOfOrigin.isAcceptableOrUnknown(
          data['country_of_origin']!,
          _countryOfOriginMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  MangaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MangaRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      titleRomaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_romaji'],
      )!,
      titleEnglish: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_english'],
      ),
      titleNative: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_native'],
      ),
      synonymsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synonyms_json'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      )!,
      bannerUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_url'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      genresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres_json'],
      )!,
      averageScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_score'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      chaptersCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapters_count'],
      ),
      startYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_year'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      countryOfOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_of_origin'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MangasTable createAlias(String alias) {
    return $MangasTable(attachedDatabase, alias);
  }
}

class MangaRow extends DataClass implements Insertable<MangaRow> {
  final int anilistMangaId;
  final String titleRomaji;
  final String? titleEnglish;
  final String? titleNative;
  final String synonymsJson;
  final String coverUrl;
  final String bannerUrl;
  final String description;
  final String genresJson;
  final int? averageScore;
  final String? status;
  final int? chaptersCount;
  final int? startYear;
  final String? format;
  final String? countryOfOrigin;
  final int updatedAt;
  const MangaRow({
    required this.anilistMangaId,
    required this.titleRomaji,
    this.titleEnglish,
    this.titleNative,
    required this.synonymsJson,
    required this.coverUrl,
    required this.bannerUrl,
    required this.description,
    required this.genresJson,
    this.averageScore,
    this.status,
    this.chaptersCount,
    this.startYear,
    this.format,
    this.countryOfOrigin,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['title_romaji'] = Variable<String>(titleRomaji);
    if (!nullToAbsent || titleEnglish != null) {
      map['title_english'] = Variable<String>(titleEnglish);
    }
    if (!nullToAbsent || titleNative != null) {
      map['title_native'] = Variable<String>(titleNative);
    }
    map['synonyms_json'] = Variable<String>(synonymsJson);
    map['cover_url'] = Variable<String>(coverUrl);
    map['banner_url'] = Variable<String>(bannerUrl);
    map['description'] = Variable<String>(description);
    map['genres_json'] = Variable<String>(genresJson);
    if (!nullToAbsent || averageScore != null) {
      map['average_score'] = Variable<int>(averageScore);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || chaptersCount != null) {
      map['chapters_count'] = Variable<int>(chaptersCount);
    }
    if (!nullToAbsent || startYear != null) {
      map['start_year'] = Variable<int>(startYear);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    if (!nullToAbsent || countryOfOrigin != null) {
      map['country_of_origin'] = Variable<String>(countryOfOrigin);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MangasCompanion toCompanion(bool nullToAbsent) {
    return MangasCompanion(
      anilistMangaId: Value(anilistMangaId),
      titleRomaji: Value(titleRomaji),
      titleEnglish: titleEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(titleEnglish),
      titleNative: titleNative == null && nullToAbsent
          ? const Value.absent()
          : Value(titleNative),
      synonymsJson: Value(synonymsJson),
      coverUrl: Value(coverUrl),
      bannerUrl: Value(bannerUrl),
      description: Value(description),
      genresJson: Value(genresJson),
      averageScore: averageScore == null && nullToAbsent
          ? const Value.absent()
          : Value(averageScore),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      chaptersCount: chaptersCount == null && nullToAbsent
          ? const Value.absent()
          : Value(chaptersCount),
      startYear: startYear == null && nullToAbsent
          ? const Value.absent()
          : Value(startYear),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      countryOfOrigin: countryOfOrigin == null && nullToAbsent
          ? const Value.absent()
          : Value(countryOfOrigin),
      updatedAt: Value(updatedAt),
    );
  }

  factory MangaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MangaRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      titleRomaji: serializer.fromJson<String>(json['titleRomaji']),
      titleEnglish: serializer.fromJson<String?>(json['titleEnglish']),
      titleNative: serializer.fromJson<String?>(json['titleNative']),
      synonymsJson: serializer.fromJson<String>(json['synonymsJson']),
      coverUrl: serializer.fromJson<String>(json['coverUrl']),
      bannerUrl: serializer.fromJson<String>(json['bannerUrl']),
      description: serializer.fromJson<String>(json['description']),
      genresJson: serializer.fromJson<String>(json['genresJson']),
      averageScore: serializer.fromJson<int?>(json['averageScore']),
      status: serializer.fromJson<String?>(json['status']),
      chaptersCount: serializer.fromJson<int?>(json['chaptersCount']),
      startYear: serializer.fromJson<int?>(json['startYear']),
      format: serializer.fromJson<String?>(json['format']),
      countryOfOrigin: serializer.fromJson<String?>(json['countryOfOrigin']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'titleRomaji': serializer.toJson<String>(titleRomaji),
      'titleEnglish': serializer.toJson<String?>(titleEnglish),
      'titleNative': serializer.toJson<String?>(titleNative),
      'synonymsJson': serializer.toJson<String>(synonymsJson),
      'coverUrl': serializer.toJson<String>(coverUrl),
      'bannerUrl': serializer.toJson<String>(bannerUrl),
      'description': serializer.toJson<String>(description),
      'genresJson': serializer.toJson<String>(genresJson),
      'averageScore': serializer.toJson<int?>(averageScore),
      'status': serializer.toJson<String?>(status),
      'chaptersCount': serializer.toJson<int?>(chaptersCount),
      'startYear': serializer.toJson<int?>(startYear),
      'format': serializer.toJson<String?>(format),
      'countryOfOrigin': serializer.toJson<String?>(countryOfOrigin),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MangaRow copyWith({
    int? anilistMangaId,
    String? titleRomaji,
    Value<String?> titleEnglish = const Value.absent(),
    Value<String?> titleNative = const Value.absent(),
    String? synonymsJson,
    String? coverUrl,
    String? bannerUrl,
    String? description,
    String? genresJson,
    Value<int?> averageScore = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<int?> chaptersCount = const Value.absent(),
    Value<int?> startYear = const Value.absent(),
    Value<String?> format = const Value.absent(),
    Value<String?> countryOfOrigin = const Value.absent(),
    int? updatedAt,
  }) => MangaRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    titleRomaji: titleRomaji ?? this.titleRomaji,
    titleEnglish: titleEnglish.present ? titleEnglish.value : this.titleEnglish,
    titleNative: titleNative.present ? titleNative.value : this.titleNative,
    synonymsJson: synonymsJson ?? this.synonymsJson,
    coverUrl: coverUrl ?? this.coverUrl,
    bannerUrl: bannerUrl ?? this.bannerUrl,
    description: description ?? this.description,
    genresJson: genresJson ?? this.genresJson,
    averageScore: averageScore.present ? averageScore.value : this.averageScore,
    status: status.present ? status.value : this.status,
    chaptersCount: chaptersCount.present
        ? chaptersCount.value
        : this.chaptersCount,
    startYear: startYear.present ? startYear.value : this.startYear,
    format: format.present ? format.value : this.format,
    countryOfOrigin: countryOfOrigin.present
        ? countryOfOrigin.value
        : this.countryOfOrigin,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MangaRow copyWithCompanion(MangasCompanion data) {
    return MangaRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      titleRomaji: data.titleRomaji.present
          ? data.titleRomaji.value
          : this.titleRomaji,
      titleEnglish: data.titleEnglish.present
          ? data.titleEnglish.value
          : this.titleEnglish,
      titleNative: data.titleNative.present
          ? data.titleNative.value
          : this.titleNative,
      synonymsJson: data.synonymsJson.present
          ? data.synonymsJson.value
          : this.synonymsJson,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      bannerUrl: data.bannerUrl.present ? data.bannerUrl.value : this.bannerUrl,
      description: data.description.present
          ? data.description.value
          : this.description,
      genresJson: data.genresJson.present
          ? data.genresJson.value
          : this.genresJson,
      averageScore: data.averageScore.present
          ? data.averageScore.value
          : this.averageScore,
      status: data.status.present ? data.status.value : this.status,
      chaptersCount: data.chaptersCount.present
          ? data.chaptersCount.value
          : this.chaptersCount,
      startYear: data.startYear.present ? data.startYear.value : this.startYear,
      format: data.format.present ? data.format.value : this.format,
      countryOfOrigin: data.countryOfOrigin.present
          ? data.countryOfOrigin.value
          : this.countryOfOrigin,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MangaRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('titleRomaji: $titleRomaji, ')
          ..write('titleEnglish: $titleEnglish, ')
          ..write('titleNative: $titleNative, ')
          ..write('synonymsJson: $synonymsJson, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('description: $description, ')
          ..write('genresJson: $genresJson, ')
          ..write('averageScore: $averageScore, ')
          ..write('status: $status, ')
          ..write('chaptersCount: $chaptersCount, ')
          ..write('startYear: $startYear, ')
          ..write('format: $format, ')
          ..write('countryOfOrigin: $countryOfOrigin, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    titleRomaji,
    titleEnglish,
    titleNative,
    synonymsJson,
    coverUrl,
    bannerUrl,
    description,
    genresJson,
    averageScore,
    status,
    chaptersCount,
    startYear,
    format,
    countryOfOrigin,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MangaRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.titleRomaji == this.titleRomaji &&
          other.titleEnglish == this.titleEnglish &&
          other.titleNative == this.titleNative &&
          other.synonymsJson == this.synonymsJson &&
          other.coverUrl == this.coverUrl &&
          other.bannerUrl == this.bannerUrl &&
          other.description == this.description &&
          other.genresJson == this.genresJson &&
          other.averageScore == this.averageScore &&
          other.status == this.status &&
          other.chaptersCount == this.chaptersCount &&
          other.startYear == this.startYear &&
          other.format == this.format &&
          other.countryOfOrigin == this.countryOfOrigin &&
          other.updatedAt == this.updatedAt);
}

class MangasCompanion extends UpdateCompanion<MangaRow> {
  final Value<int> anilistMangaId;
  final Value<String> titleRomaji;
  final Value<String?> titleEnglish;
  final Value<String?> titleNative;
  final Value<String> synonymsJson;
  final Value<String> coverUrl;
  final Value<String> bannerUrl;
  final Value<String> description;
  final Value<String> genresJson;
  final Value<int?> averageScore;
  final Value<String?> status;
  final Value<int?> chaptersCount;
  final Value<int?> startYear;
  final Value<String?> format;
  final Value<String?> countryOfOrigin;
  final Value<int> updatedAt;
  const MangasCompanion({
    this.anilistMangaId = const Value.absent(),
    this.titleRomaji = const Value.absent(),
    this.titleEnglish = const Value.absent(),
    this.titleNative = const Value.absent(),
    this.synonymsJson = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    this.description = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.averageScore = const Value.absent(),
    this.status = const Value.absent(),
    this.chaptersCount = const Value.absent(),
    this.startYear = const Value.absent(),
    this.format = const Value.absent(),
    this.countryOfOrigin = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MangasCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required String titleRomaji,
    this.titleEnglish = const Value.absent(),
    this.titleNative = const Value.absent(),
    this.synonymsJson = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.bannerUrl = const Value.absent(),
    this.description = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.averageScore = const Value.absent(),
    this.status = const Value.absent(),
    this.chaptersCount = const Value.absent(),
    this.startYear = const Value.absent(),
    this.format = const Value.absent(),
    this.countryOfOrigin = const Value.absent(),
    required int updatedAt,
  }) : titleRomaji = Value(titleRomaji),
       updatedAt = Value(updatedAt);
  static Insertable<MangaRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? titleRomaji,
    Expression<String>? titleEnglish,
    Expression<String>? titleNative,
    Expression<String>? synonymsJson,
    Expression<String>? coverUrl,
    Expression<String>? bannerUrl,
    Expression<String>? description,
    Expression<String>? genresJson,
    Expression<int>? averageScore,
    Expression<String>? status,
    Expression<int>? chaptersCount,
    Expression<int>? startYear,
    Expression<String>? format,
    Expression<String>? countryOfOrigin,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (titleRomaji != null) 'title_romaji': titleRomaji,
      if (titleEnglish != null) 'title_english': titleEnglish,
      if (titleNative != null) 'title_native': titleNative,
      if (synonymsJson != null) 'synonyms_json': synonymsJson,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (bannerUrl != null) 'banner_url': bannerUrl,
      if (description != null) 'description': description,
      if (genresJson != null) 'genres_json': genresJson,
      if (averageScore != null) 'average_score': averageScore,
      if (status != null) 'status': status,
      if (chaptersCount != null) 'chapters_count': chaptersCount,
      if (startYear != null) 'start_year': startYear,
      if (format != null) 'format': format,
      if (countryOfOrigin != null) 'country_of_origin': countryOfOrigin,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MangasCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? titleRomaji,
    Value<String?>? titleEnglish,
    Value<String?>? titleNative,
    Value<String>? synonymsJson,
    Value<String>? coverUrl,
    Value<String>? bannerUrl,
    Value<String>? description,
    Value<String>? genresJson,
    Value<int?>? averageScore,
    Value<String?>? status,
    Value<int?>? chaptersCount,
    Value<int?>? startYear,
    Value<String?>? format,
    Value<String?>? countryOfOrigin,
    Value<int>? updatedAt,
  }) {
    return MangasCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      titleRomaji: titleRomaji ?? this.titleRomaji,
      titleEnglish: titleEnglish ?? this.titleEnglish,
      titleNative: titleNative ?? this.titleNative,
      synonymsJson: synonymsJson ?? this.synonymsJson,
      coverUrl: coverUrl ?? this.coverUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      description: description ?? this.description,
      genresJson: genresJson ?? this.genresJson,
      averageScore: averageScore ?? this.averageScore,
      status: status ?? this.status,
      chaptersCount: chaptersCount ?? this.chaptersCount,
      startYear: startYear ?? this.startYear,
      format: format ?? this.format,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (titleRomaji.present) {
      map['title_romaji'] = Variable<String>(titleRomaji.value);
    }
    if (titleEnglish.present) {
      map['title_english'] = Variable<String>(titleEnglish.value);
    }
    if (titleNative.present) {
      map['title_native'] = Variable<String>(titleNative.value);
    }
    if (synonymsJson.present) {
      map['synonyms_json'] = Variable<String>(synonymsJson.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (bannerUrl.present) {
      map['banner_url'] = Variable<String>(bannerUrl.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (genresJson.present) {
      map['genres_json'] = Variable<String>(genresJson.value);
    }
    if (averageScore.present) {
      map['average_score'] = Variable<int>(averageScore.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (chaptersCount.present) {
      map['chapters_count'] = Variable<int>(chaptersCount.value);
    }
    if (startYear.present) {
      map['start_year'] = Variable<int>(startYear.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (countryOfOrigin.present) {
      map['country_of_origin'] = Variable<String>(countryOfOrigin.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MangasCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('titleRomaji: $titleRomaji, ')
          ..write('titleEnglish: $titleEnglish, ')
          ..write('titleNative: $titleNative, ')
          ..write('synonymsJson: $synonymsJson, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('bannerUrl: $bannerUrl, ')
          ..write('description: $description, ')
          ..write('genresJson: $genresJson, ')
          ..write('averageScore: $averageScore, ')
          ..write('status: $status, ')
          ..write('chaptersCount: $chaptersCount, ')
          ..write('startYear: $startYear, ')
          ..write('format: $format, ')
          ..write('countryOfOrigin: $countryOfOrigin, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, FavoriteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    addedAt,
    notificationsEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  FavoriteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class FavoriteRow extends DataClass implements Insertable<FavoriteRow> {
  final int anilistMangaId;
  final int addedAt;
  final bool notificationsEnabled;
  const FavoriteRow({
    required this.anilistMangaId,
    required this.addedAt,
    required this.notificationsEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['added_at'] = Variable<int>(addedAt);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      anilistMangaId: Value(anilistMangaId),
      addedAt: Value(addedAt),
      notificationsEnabled: Value(notificationsEnabled),
    );
  }

  factory FavoriteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'addedAt': serializer.toJson<int>(addedAt),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
    };
  }

  FavoriteRow copyWith({
    int? anilistMangaId,
    int? addedAt,
    bool? notificationsEnabled,
  }) => FavoriteRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    addedAt: addedAt ?? this.addedAt,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
  FavoriteRow copyWithCompanion(FavoritesCompanion data) {
    return FavoriteRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('addedAt: $addedAt, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(anilistMangaId, addedAt, notificationsEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.addedAt == this.addedAt &&
          other.notificationsEnabled == this.notificationsEnabled);
}

class FavoritesCompanion extends UpdateCompanion<FavoriteRow> {
  final Value<int> anilistMangaId;
  final Value<int> addedAt;
  final Value<bool> notificationsEnabled;
  const FavoritesCompanion({
    this.anilistMangaId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required int addedAt,
    this.notificationsEnabled = const Value.absent(),
  }) : addedAt = Value(addedAt);
  static Insertable<FavoriteRow> custom({
    Expression<int>? anilistMangaId,
    Expression<int>? addedAt,
    Expression<bool>? notificationsEnabled,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (addedAt != null) 'added_at': addedAt,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<int>? addedAt,
    Value<bool>? notificationsEnabled,
  }) {
    return FavoritesCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      addedAt: addedAt ?? this.addedAt,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('addedAt: $addedAt, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }
}

class $RecentlyReadTable extends RecentlyRead
    with TableInfo<$RecentlyReadTable, RecentlyReadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentlyReadTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<int> lastOpenedAt = GeneratedColumn<int>(
    'last_opened_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [anilistMangaId, lastOpenedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recently_read';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentlyReadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  RecentlyReadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentlyReadRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_opened_at'],
      )!,
    );
  }

  @override
  $RecentlyReadTable createAlias(String alias) {
    return $RecentlyReadTable(attachedDatabase, alias);
  }
}

class RecentlyReadRow extends DataClass implements Insertable<RecentlyReadRow> {
  final int anilistMangaId;
  final int lastOpenedAt;
  const RecentlyReadRow({
    required this.anilistMangaId,
    required this.lastOpenedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['last_opened_at'] = Variable<int>(lastOpenedAt);
    return map;
  }

  RecentlyReadCompanion toCompanion(bool nullToAbsent) {
    return RecentlyReadCompanion(
      anilistMangaId: Value(anilistMangaId),
      lastOpenedAt: Value(lastOpenedAt),
    );
  }

  factory RecentlyReadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentlyReadRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      lastOpenedAt: serializer.fromJson<int>(json['lastOpenedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'lastOpenedAt': serializer.toJson<int>(lastOpenedAt),
    };
  }

  RecentlyReadRow copyWith({int? anilistMangaId, int? lastOpenedAt}) =>
      RecentlyReadRow(
        anilistMangaId: anilistMangaId ?? this.anilistMangaId,
        lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      );
  RecentlyReadRow copyWithCompanion(RecentlyReadCompanion data) {
    return RecentlyReadRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentlyReadRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anilistMangaId, lastOpenedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentlyReadRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.lastOpenedAt == this.lastOpenedAt);
}

class RecentlyReadCompanion extends UpdateCompanion<RecentlyReadRow> {
  final Value<int> anilistMangaId;
  final Value<int> lastOpenedAt;
  const RecentlyReadCompanion({
    this.anilistMangaId = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
  });
  RecentlyReadCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required int lastOpenedAt,
  }) : lastOpenedAt = Value(lastOpenedAt);
  static Insertable<RecentlyReadRow> custom({
    Expression<int>? anilistMangaId,
    Expression<int>? lastOpenedAt,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
    });
  }

  RecentlyReadCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<int>? lastOpenedAt,
  }) {
    return RecentlyReadCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<int>(lastOpenedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentlyReadCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressEntriesTable extends ReadingProgressEntries
    with TableInfo<$ReadingProgressEntriesTable, ReadingProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageIndexMeta = const VerificationMeta(
    'pageIndex',
  );
  @override
  late final GeneratedColumn<int> pageIndex = GeneratedColumn<int>(
    'page_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pageOffsetFractionMeta =
      const VerificationMeta('pageOffsetFraction');
  @override
  late final GeneratedColumn<double> pageOffsetFraction =
      GeneratedColumn<double>(
        'page_offset_fraction',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _chapterProgressMeta = const VerificationMeta(
    'chapterProgress',
  );
  @override
  late final GeneratedColumn<double> chapterProgress = GeneratedColumn<double>(
    'chapter_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    chapterId,
    pageIndex,
    pageOffsetFraction,
    chapterProgress,
    completed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    }
    if (data.containsKey('page_offset_fraction')) {
      context.handle(
        _pageOffsetFractionMeta,
        pageOffsetFraction.isAcceptableOrUnknown(
          data['page_offset_fraction']!,
          _pageOffsetFractionMeta,
        ),
      );
    }
    if (data.containsKey('chapter_progress')) {
      context.handle(
        _chapterProgressMeta,
        chapterProgress.isAcceptableOrUnknown(
          data['chapter_progress']!,
          _chapterProgressMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  ReadingProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      pageOffsetFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}page_offset_fraction'],
      )!,
      chapterProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chapter_progress'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressEntriesTable createAlias(String alias) {
    return $ReadingProgressEntriesTable(attachedDatabase, alias);
  }
}

class ReadingProgressRow extends DataClass
    implements Insertable<ReadingProgressRow> {
  final int anilistMangaId;
  final String chapterId;
  final int pageIndex;
  final double pageOffsetFraction;
  final double chapterProgress;
  final bool completed;
  final int updatedAt;
  const ReadingProgressRow({
    required this.anilistMangaId,
    required this.chapterId,
    required this.pageIndex,
    required this.pageOffsetFraction,
    required this.chapterProgress,
    required this.completed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['chapter_id'] = Variable<String>(chapterId);
    map['page_index'] = Variable<int>(pageIndex);
    map['page_offset_fraction'] = Variable<double>(pageOffsetFraction);
    map['chapter_progress'] = Variable<double>(chapterProgress);
    map['completed'] = Variable<bool>(completed);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ReadingProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressEntriesCompanion(
      anilistMangaId: Value(anilistMangaId),
      chapterId: Value(chapterId),
      pageIndex: Value(pageIndex),
      pageOffsetFraction: Value(pageOffsetFraction),
      chapterProgress: Value(chapterProgress),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      pageOffsetFraction: serializer.fromJson<double>(
        json['pageOffsetFraction'],
      ),
      chapterProgress: serializer.fromJson<double>(json['chapterProgress']),
      completed: serializer.fromJson<bool>(json['completed']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'chapterId': serializer.toJson<String>(chapterId),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'pageOffsetFraction': serializer.toJson<double>(pageOffsetFraction),
      'chapterProgress': serializer.toJson<double>(chapterProgress),
      'completed': serializer.toJson<bool>(completed),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ReadingProgressRow copyWith({
    int? anilistMangaId,
    String? chapterId,
    int? pageIndex,
    double? pageOffsetFraction,
    double? chapterProgress,
    bool? completed,
    int? updatedAt,
  }) => ReadingProgressRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    chapterId: chapterId ?? this.chapterId,
    pageIndex: pageIndex ?? this.pageIndex,
    pageOffsetFraction: pageOffsetFraction ?? this.pageOffsetFraction,
    chapterProgress: chapterProgress ?? this.chapterProgress,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingProgressRow copyWithCompanion(ReadingProgressEntriesCompanion data) {
    return ReadingProgressRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      pageOffsetFraction: data.pageOffsetFraction.present
          ? data.pageOffsetFraction.value
          : this.pageOffsetFraction,
      chapterProgress: data.chapterProgress.present
          ? data.chapterProgress.value
          : this.chapterProgress,
      completed: data.completed.present ? data.completed.value : this.completed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageOffsetFraction: $pageOffsetFraction, ')
          ..write('chapterProgress: $chapterProgress, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    chapterId,
    pageIndex,
    pageOffsetFraction,
    chapterProgress,
    completed,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.chapterId == this.chapterId &&
          other.pageIndex == this.pageIndex &&
          other.pageOffsetFraction == this.pageOffsetFraction &&
          other.chapterProgress == this.chapterProgress &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressEntriesCompanion
    extends UpdateCompanion<ReadingProgressRow> {
  final Value<int> anilistMangaId;
  final Value<String> chapterId;
  final Value<int> pageIndex;
  final Value<double> pageOffsetFraction;
  final Value<double> chapterProgress;
  final Value<bool> completed;
  final Value<int> updatedAt;
  const ReadingProgressEntriesCompanion({
    this.anilistMangaId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.pageOffsetFraction = const Value.absent(),
    this.chapterProgress = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingProgressEntriesCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required String chapterId,
    this.pageIndex = const Value.absent(),
    this.pageOffsetFraction = const Value.absent(),
    this.chapterProgress = const Value.absent(),
    this.completed = const Value.absent(),
    required int updatedAt,
  }) : chapterId = Value(chapterId),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? chapterId,
    Expression<int>? pageIndex,
    Expression<double>? pageOffsetFraction,
    Expression<double>? chapterProgress,
    Expression<bool>? completed,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (pageIndex != null) 'page_index': pageIndex,
      if (pageOffsetFraction != null)
        'page_offset_fraction': pageOffsetFraction,
      if (chapterProgress != null) 'chapter_progress': chapterProgress,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingProgressEntriesCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? chapterId,
    Value<int>? pageIndex,
    Value<double>? pageOffsetFraction,
    Value<double>? chapterProgress,
    Value<bool>? completed,
    Value<int>? updatedAt,
  }) {
    return ReadingProgressEntriesCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      chapterId: chapterId ?? this.chapterId,
      pageIndex: pageIndex ?? this.pageIndex,
      pageOffsetFraction: pageOffsetFraction ?? this.pageOffsetFraction,
      chapterProgress: chapterProgress ?? this.chapterProgress,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    if (pageOffsetFraction.present) {
      map['page_offset_fraction'] = Variable<double>(pageOffsetFraction.value);
    }
    if (chapterProgress.present) {
      map['chapter_progress'] = Variable<double>(chapterProgress.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressEntriesCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageOffsetFraction: $pageOffsetFraction, ')
          ..write('chapterProgress: $chapterProgress, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadChaptersTable extends ReadChapters
    with TableInfo<$ReadChaptersTable, ReadChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _legacySourceIndexMeta = const VerificationMeta(
    'legacySourceIndex',
  );
  @override
  late final GeneratedColumn<int> legacySourceIndex = GeneratedColumn<int>(
    'legacy_source_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    chapterId,
    legacySourceIndex,
    readAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistMangaIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('legacy_source_index')) {
      context.handle(
        _legacySourceIndexMeta,
        legacySourceIndex.isAcceptableOrUnknown(
          data['legacy_source_index']!,
          _legacySourceIndexMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    } else if (isInserting) {
      context.missing(_readAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId, chapterId};
  @override
  ReadChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadChapterRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      legacySourceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}legacy_source_index'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_at'],
      )!,
    );
  }

  @override
  $ReadChaptersTable createAlias(String alias) {
    return $ReadChaptersTable(attachedDatabase, alias);
  }
}

class ReadChapterRow extends DataClass implements Insertable<ReadChapterRow> {
  final int anilistMangaId;
  final String chapterId;
  final int? legacySourceIndex;
  final int readAt;
  const ReadChapterRow({
    required this.anilistMangaId,
    required this.chapterId,
    this.legacySourceIndex,
    required this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['chapter_id'] = Variable<String>(chapterId);
    if (!nullToAbsent || legacySourceIndex != null) {
      map['legacy_source_index'] = Variable<int>(legacySourceIndex);
    }
    map['read_at'] = Variable<int>(readAt);
    return map;
  }

  ReadChaptersCompanion toCompanion(bool nullToAbsent) {
    return ReadChaptersCompanion(
      anilistMangaId: Value(anilistMangaId),
      chapterId: Value(chapterId),
      legacySourceIndex: legacySourceIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(legacySourceIndex),
      readAt: Value(readAt),
    );
  }

  factory ReadChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadChapterRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      legacySourceIndex: serializer.fromJson<int?>(json['legacySourceIndex']),
      readAt: serializer.fromJson<int>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'chapterId': serializer.toJson<String>(chapterId),
      'legacySourceIndex': serializer.toJson<int?>(legacySourceIndex),
      'readAt': serializer.toJson<int>(readAt),
    };
  }

  ReadChapterRow copyWith({
    int? anilistMangaId,
    String? chapterId,
    Value<int?> legacySourceIndex = const Value.absent(),
    int? readAt,
  }) => ReadChapterRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    chapterId: chapterId ?? this.chapterId,
    legacySourceIndex: legacySourceIndex.present
        ? legacySourceIndex.value
        : this.legacySourceIndex,
    readAt: readAt ?? this.readAt,
  );
  ReadChapterRow copyWithCompanion(ReadChaptersCompanion data) {
    return ReadChapterRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      legacySourceIndex: data.legacySourceIndex.present
          ? data.legacySourceIndex.value
          : this.legacySourceIndex,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadChapterRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('legacySourceIndex: $legacySourceIndex, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(anilistMangaId, chapterId, legacySourceIndex, readAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadChapterRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.chapterId == this.chapterId &&
          other.legacySourceIndex == this.legacySourceIndex &&
          other.readAt == this.readAt);
}

class ReadChaptersCompanion extends UpdateCompanion<ReadChapterRow> {
  final Value<int> anilistMangaId;
  final Value<String> chapterId;
  final Value<int?> legacySourceIndex;
  final Value<int> readAt;
  final Value<int> rowid;
  const ReadChaptersCompanion({
    this.anilistMangaId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.legacySourceIndex = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadChaptersCompanion.insert({
    required int anilistMangaId,
    required String chapterId,
    this.legacySourceIndex = const Value.absent(),
    required int readAt,
    this.rowid = const Value.absent(),
  }) : anilistMangaId = Value(anilistMangaId),
       chapterId = Value(chapterId),
       readAt = Value(readAt);
  static Insertable<ReadChapterRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? chapterId,
    Expression<int>? legacySourceIndex,
    Expression<int>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (legacySourceIndex != null) 'legacy_source_index': legacySourceIndex,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadChaptersCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? chapterId,
    Value<int?>? legacySourceIndex,
    Value<int>? readAt,
    Value<int>? rowid,
  }) {
    return ReadChaptersCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      chapterId: chapterId ?? this.chapterId,
      legacySourceIndex: legacySourceIndex ?? this.legacySourceIndex,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (legacySourceIndex.present) {
      map['legacy_source_index'] = Variable<int>(legacySourceIndex.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadChaptersCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('legacySourceIndex: $legacySourceIndex, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourceConfigurationsTable extends SourceConfigurations
    with TableInfo<$SourceConfigurationsTable, SourceConfigurationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourceConfigurationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredLanguageMeta = const VerificationMeta(
    'preferredLanguage',
  );
  @override
  late final GeneratedColumn<String> preferredLanguage =
      GeneratedColumn<String>(
        'preferred_language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('vf'),
      );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _priorityOrderMeta = const VerificationMeta(
    'priorityOrder',
  );
  @override
  late final GeneratedColumn<int> priorityOrder = GeneratedColumn<int>(
    'priority_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    baseUrl,
    preferredLanguage,
    isEnabled,
    priorityOrder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_configurations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceConfigurationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('preferred_language')) {
      context.handle(
        _preferredLanguageMeta,
        preferredLanguage.isAcceptableOrUnknown(
          data['preferred_language']!,
          _preferredLanguageMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('priority_order')) {
      context.handle(
        _priorityOrderMeta,
        priorityOrder.isAcceptableOrUnknown(
          data['priority_order']!,
          _priorityOrderMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  SourceConfigurationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceConfigurationRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      preferredLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_language'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      priorityOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SourceConfigurationsTable createAlias(String alias) {
    return $SourceConfigurationsTable(attachedDatabase, alias);
  }
}

class SourceConfigurationRow extends DataClass
    implements Insertable<SourceConfigurationRow> {
  final String sourceId;
  final String baseUrl;
  final String preferredLanguage;
  final bool isEnabled;
  final int priorityOrder;
  final int updatedAt;
  const SourceConfigurationRow({
    required this.sourceId,
    required this.baseUrl,
    required this.preferredLanguage,
    required this.isEnabled,
    required this.priorityOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['base_url'] = Variable<String>(baseUrl);
    map['preferred_language'] = Variable<String>(preferredLanguage);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['priority_order'] = Variable<int>(priorityOrder);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SourceConfigurationsCompanion toCompanion(bool nullToAbsent) {
    return SourceConfigurationsCompanion(
      sourceId: Value(sourceId),
      baseUrl: Value(baseUrl),
      preferredLanguage: Value(preferredLanguage),
      isEnabled: Value(isEnabled),
      priorityOrder: Value(priorityOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory SourceConfigurationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceConfigurationRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      preferredLanguage: serializer.fromJson<String>(json['preferredLanguage']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      priorityOrder: serializer.fromJson<int>(json['priorityOrder']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'preferredLanguage': serializer.toJson<String>(preferredLanguage),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'priorityOrder': serializer.toJson<int>(priorityOrder),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SourceConfigurationRow copyWith({
    String? sourceId,
    String? baseUrl,
    String? preferredLanguage,
    bool? isEnabled,
    int? priorityOrder,
    int? updatedAt,
  }) => SourceConfigurationRow(
    sourceId: sourceId ?? this.sourceId,
    baseUrl: baseUrl ?? this.baseUrl,
    preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    isEnabled: isEnabled ?? this.isEnabled,
    priorityOrder: priorityOrder ?? this.priorityOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SourceConfigurationRow copyWithCompanion(SourceConfigurationsCompanion data) {
    return SourceConfigurationRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      preferredLanguage: data.preferredLanguage.present
          ? data.preferredLanguage.value
          : this.preferredLanguage,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      priorityOrder: data.priorityOrder.present
          ? data.priorityOrder.value
          : this.priorityOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceConfigurationRow(')
          ..write('sourceId: $sourceId, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('preferredLanguage: $preferredLanguage, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('priorityOrder: $priorityOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    baseUrl,
    preferredLanguage,
    isEnabled,
    priorityOrder,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceConfigurationRow &&
          other.sourceId == this.sourceId &&
          other.baseUrl == this.baseUrl &&
          other.preferredLanguage == this.preferredLanguage &&
          other.isEnabled == this.isEnabled &&
          other.priorityOrder == this.priorityOrder &&
          other.updatedAt == this.updatedAt);
}

class SourceConfigurationsCompanion
    extends UpdateCompanion<SourceConfigurationRow> {
  final Value<String> sourceId;
  final Value<String> baseUrl;
  final Value<String> preferredLanguage;
  final Value<bool> isEnabled;
  final Value<int> priorityOrder;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SourceConfigurationsCompanion({
    this.sourceId = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.preferredLanguage = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.priorityOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceConfigurationsCompanion.insert({
    required String sourceId,
    required String baseUrl,
    this.preferredLanguage = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.priorityOrder = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       baseUrl = Value(baseUrl),
       updatedAt = Value(updatedAt);
  static Insertable<SourceConfigurationRow> custom({
    Expression<String>? sourceId,
    Expression<String>? baseUrl,
    Expression<String>? preferredLanguage,
    Expression<bool>? isEnabled,
    Expression<int>? priorityOrder,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (baseUrl != null) 'base_url': baseUrl,
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (priorityOrder != null) 'priority_order': priorityOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceConfigurationsCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? baseUrl,
    Value<String>? preferredLanguage,
    Value<bool>? isEnabled,
    Value<int>? priorityOrder,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SourceConfigurationsCompanion(
      sourceId: sourceId ?? this.sourceId,
      baseUrl: baseUrl ?? this.baseUrl,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isEnabled: isEnabled ?? this.isEnabled,
      priorityOrder: priorityOrder ?? this.priorityOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (preferredLanguage.present) {
      map['preferred_language'] = Variable<String>(preferredLanguage.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (priorityOrder.present) {
      map['priority_order'] = Variable<int>(priorityOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceConfigurationsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('preferredLanguage: $preferredLanguage, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('priorityOrder: $priorityOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SourceAssociationsTable extends SourceAssociations
    with TableInfo<$SourceAssociationsTable, SourceAssociationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourceAssociationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_configurations (source_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceTitleMeta = const VerificationMeta(
    'sourceTitle',
  );
  @override
  late final GeneratedColumn<String> sourceTitle = GeneratedColumn<String>(
    'source_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cataloguePathMeta = const VerificationMeta(
    'cataloguePath',
  );
  @override
  late final GeneratedColumn<String> cataloguePath = GeneratedColumn<String>(
    'catalogue_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readerPathMeta = const VerificationMeta(
    'readerPath',
  );
  @override
  late final GeneratedColumn<String> readerPath = GeneratedColumn<String>(
    'reader_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('vf'),
  );
  static const VerificationMeta _isUserConfirmedMeta = const VerificationMeta(
    'isUserConfirmed',
  );
  @override
  late final GeneratedColumn<bool> isUserConfirmed = GeneratedColumn<bool>(
    'is_user_confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_user_confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _matchScoreMeta = const VerificationMeta(
    'matchScore',
  );
  @override
  late final GeneratedColumn<double> matchScore = GeneratedColumn<double>(
    'match_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    sourceId,
    sourceTitle,
    cataloguePath,
    readerPath,
    language,
    isUserConfirmed,
    matchScore,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_associations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceAssociationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistMangaIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_title')) {
      context.handle(
        _sourceTitleMeta,
        sourceTitle.isAcceptableOrUnknown(
          data['source_title']!,
          _sourceTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceTitleMeta);
    }
    if (data.containsKey('catalogue_path')) {
      context.handle(
        _cataloguePathMeta,
        cataloguePath.isAcceptableOrUnknown(
          data['catalogue_path']!,
          _cataloguePathMeta,
        ),
      );
    }
    if (data.containsKey('reader_path')) {
      context.handle(
        _readerPathMeta,
        readerPath.isAcceptableOrUnknown(data['reader_path']!, _readerPathMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('is_user_confirmed')) {
      context.handle(
        _isUserConfirmedMeta,
        isUserConfirmed.isAcceptableOrUnknown(
          data['is_user_confirmed']!,
          _isUserConfirmedMeta,
        ),
      );
    }
    if (data.containsKey('match_score')) {
      context.handle(
        _matchScoreMeta,
        matchScore.isAcceptableOrUnknown(data['match_score']!, _matchScoreMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId, sourceId};
  @override
  SourceAssociationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceAssociationRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_title'],
      )!,
      cataloguePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalogue_path'],
      ),
      readerPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reader_path'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      isUserConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_user_confirmed'],
      )!,
      matchScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}match_score'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SourceAssociationsTable createAlias(String alias) {
    return $SourceAssociationsTable(attachedDatabase, alias);
  }
}

class SourceAssociationRow extends DataClass
    implements Insertable<SourceAssociationRow> {
  final int anilistMangaId;
  final String sourceId;
  final String sourceTitle;
  final String? cataloguePath;
  final String? readerPath;
  final String language;
  final bool isUserConfirmed;
  final double matchScore;
  final int updatedAt;
  const SourceAssociationRow({
    required this.anilistMangaId,
    required this.sourceId,
    required this.sourceTitle,
    this.cataloguePath,
    this.readerPath,
    required this.language,
    required this.isUserConfirmed,
    required this.matchScore,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['source_id'] = Variable<String>(sourceId);
    map['source_title'] = Variable<String>(sourceTitle);
    if (!nullToAbsent || cataloguePath != null) {
      map['catalogue_path'] = Variable<String>(cataloguePath);
    }
    if (!nullToAbsent || readerPath != null) {
      map['reader_path'] = Variable<String>(readerPath);
    }
    map['language'] = Variable<String>(language);
    map['is_user_confirmed'] = Variable<bool>(isUserConfirmed);
    map['match_score'] = Variable<double>(matchScore);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SourceAssociationsCompanion toCompanion(bool nullToAbsent) {
    return SourceAssociationsCompanion(
      anilistMangaId: Value(anilistMangaId),
      sourceId: Value(sourceId),
      sourceTitle: Value(sourceTitle),
      cataloguePath: cataloguePath == null && nullToAbsent
          ? const Value.absent()
          : Value(cataloguePath),
      readerPath: readerPath == null && nullToAbsent
          ? const Value.absent()
          : Value(readerPath),
      language: Value(language),
      isUserConfirmed: Value(isUserConfirmed),
      matchScore: Value(matchScore),
      updatedAt: Value(updatedAt),
    );
  }

  factory SourceAssociationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceAssociationRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      sourceTitle: serializer.fromJson<String>(json['sourceTitle']),
      cataloguePath: serializer.fromJson<String?>(json['cataloguePath']),
      readerPath: serializer.fromJson<String?>(json['readerPath']),
      language: serializer.fromJson<String>(json['language']),
      isUserConfirmed: serializer.fromJson<bool>(json['isUserConfirmed']),
      matchScore: serializer.fromJson<double>(json['matchScore']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'sourceId': serializer.toJson<String>(sourceId),
      'sourceTitle': serializer.toJson<String>(sourceTitle),
      'cataloguePath': serializer.toJson<String?>(cataloguePath),
      'readerPath': serializer.toJson<String?>(readerPath),
      'language': serializer.toJson<String>(language),
      'isUserConfirmed': serializer.toJson<bool>(isUserConfirmed),
      'matchScore': serializer.toJson<double>(matchScore),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SourceAssociationRow copyWith({
    int? anilistMangaId,
    String? sourceId,
    String? sourceTitle,
    Value<String?> cataloguePath = const Value.absent(),
    Value<String?> readerPath = const Value.absent(),
    String? language,
    bool? isUserConfirmed,
    double? matchScore,
    int? updatedAt,
  }) => SourceAssociationRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    sourceId: sourceId ?? this.sourceId,
    sourceTitle: sourceTitle ?? this.sourceTitle,
    cataloguePath: cataloguePath.present
        ? cataloguePath.value
        : this.cataloguePath,
    readerPath: readerPath.present ? readerPath.value : this.readerPath,
    language: language ?? this.language,
    isUserConfirmed: isUserConfirmed ?? this.isUserConfirmed,
    matchScore: matchScore ?? this.matchScore,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SourceAssociationRow copyWithCompanion(SourceAssociationsCompanion data) {
    return SourceAssociationRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceTitle: data.sourceTitle.present
          ? data.sourceTitle.value
          : this.sourceTitle,
      cataloguePath: data.cataloguePath.present
          ? data.cataloguePath.value
          : this.cataloguePath,
      readerPath: data.readerPath.present
          ? data.readerPath.value
          : this.readerPath,
      language: data.language.present ? data.language.value : this.language,
      isUserConfirmed: data.isUserConfirmed.present
          ? data.isUserConfirmed.value
          : this.isUserConfirmed,
      matchScore: data.matchScore.present
          ? data.matchScore.value
          : this.matchScore,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceAssociationRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('cataloguePath: $cataloguePath, ')
          ..write('readerPath: $readerPath, ')
          ..write('language: $language, ')
          ..write('isUserConfirmed: $isUserConfirmed, ')
          ..write('matchScore: $matchScore, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    sourceId,
    sourceTitle,
    cataloguePath,
    readerPath,
    language,
    isUserConfirmed,
    matchScore,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceAssociationRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.sourceId == this.sourceId &&
          other.sourceTitle == this.sourceTitle &&
          other.cataloguePath == this.cataloguePath &&
          other.readerPath == this.readerPath &&
          other.language == this.language &&
          other.isUserConfirmed == this.isUserConfirmed &&
          other.matchScore == this.matchScore &&
          other.updatedAt == this.updatedAt);
}

class SourceAssociationsCompanion
    extends UpdateCompanion<SourceAssociationRow> {
  final Value<int> anilistMangaId;
  final Value<String> sourceId;
  final Value<String> sourceTitle;
  final Value<String?> cataloguePath;
  final Value<String?> readerPath;
  final Value<String> language;
  final Value<bool> isUserConfirmed;
  final Value<double> matchScore;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SourceAssociationsCompanion({
    this.anilistMangaId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceTitle = const Value.absent(),
    this.cataloguePath = const Value.absent(),
    this.readerPath = const Value.absent(),
    this.language = const Value.absent(),
    this.isUserConfirmed = const Value.absent(),
    this.matchScore = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceAssociationsCompanion.insert({
    required int anilistMangaId,
    required String sourceId,
    required String sourceTitle,
    this.cataloguePath = const Value.absent(),
    this.readerPath = const Value.absent(),
    this.language = const Value.absent(),
    this.isUserConfirmed = const Value.absent(),
    this.matchScore = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : anilistMangaId = Value(anilistMangaId),
       sourceId = Value(sourceId),
       sourceTitle = Value(sourceTitle),
       updatedAt = Value(updatedAt);
  static Insertable<SourceAssociationRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? sourceId,
    Expression<String>? sourceTitle,
    Expression<String>? cataloguePath,
    Expression<String>? readerPath,
    Expression<String>? language,
    Expression<bool>? isUserConfirmed,
    Expression<double>? matchScore,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceTitle != null) 'source_title': sourceTitle,
      if (cataloguePath != null) 'catalogue_path': cataloguePath,
      if (readerPath != null) 'reader_path': readerPath,
      if (language != null) 'language': language,
      if (isUserConfirmed != null) 'is_user_confirmed': isUserConfirmed,
      if (matchScore != null) 'match_score': matchScore,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceAssociationsCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? sourceId,
    Value<String>? sourceTitle,
    Value<String?>? cataloguePath,
    Value<String?>? readerPath,
    Value<String>? language,
    Value<bool>? isUserConfirmed,
    Value<double>? matchScore,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SourceAssociationsCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      sourceId: sourceId ?? this.sourceId,
      sourceTitle: sourceTitle ?? this.sourceTitle,
      cataloguePath: cataloguePath ?? this.cataloguePath,
      readerPath: readerPath ?? this.readerPath,
      language: language ?? this.language,
      isUserConfirmed: isUserConfirmed ?? this.isUserConfirmed,
      matchScore: matchScore ?? this.matchScore,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceTitle.present) {
      map['source_title'] = Variable<String>(sourceTitle.value);
    }
    if (cataloguePath.present) {
      map['catalogue_path'] = Variable<String>(cataloguePath.value);
    }
    if (readerPath.present) {
      map['reader_path'] = Variable<String>(readerPath.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (isUserConfirmed.present) {
      map['is_user_confirmed'] = Variable<bool>(isUserConfirmed.value);
    }
    if (matchScore.present) {
      map['match_score'] = Variable<double>(matchScore.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceAssociationsCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceTitle: $sourceTitle, ')
          ..write('cataloguePath: $cataloguePath, ')
          ..write('readerPath: $readerPath, ')
          ..write('language: $language, ')
          ..write('isUserConfirmed: $isUserConfirmed, ')
          ..write('matchScore: $matchScore, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadTasksTable extends DownloadTasks
    with TableInfo<$DownloadTasksTable, DownloadTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_configurations (source_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIndexMeta = const VerificationMeta(
    'sourceIndex',
  );
  @override
  late final GeneratedColumn<int> sourceIndex = GeneratedColumn<int>(
    'source_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chapterPayloadJsonMeta =
      const VerificationMeta('chapterPayloadJson');
  @override
  late final GeneratedColumn<String> chapterPayloadJson =
      GeneratedColumn<String>(
        'chapter_payload_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _downloadedPagesMeta = const VerificationMeta(
    'downloadedPages',
  );
  @override
  late final GeneratedColumn<int> downloadedPages = GeneratedColumn<int>(
    'downloaded_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPagesMeta = const VerificationMeta(
    'totalPages',
  );
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
    'total_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isProtectedMeta = const VerificationMeta(
    'isProtected',
  );
  @override
  late final GeneratedColumn<bool> isProtected = GeneratedColumn<bool>(
    'is_protected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_protected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<int> queuedAt = GeneratedColumn<int>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    taskId,
    anilistMangaId,
    sourceId,
    chapterId,
    chapterTitle,
    sourceIndex,
    chapterPayloadJson,
    status,
    progress,
    downloadedPages,
    totalPages,
    errorCode,
    errorMessage,
    isProtected,
    queuedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistMangaIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterTitleMeta);
    }
    if (data.containsKey('source_index')) {
      context.handle(
        _sourceIndexMeta,
        sourceIndex.isAcceptableOrUnknown(
          data['source_index']!,
          _sourceIndexMeta,
        ),
      );
    }
    if (data.containsKey('chapter_payload_json')) {
      context.handle(
        _chapterPayloadJsonMeta,
        chapterPayloadJson.isAcceptableOrUnknown(
          data['chapter_payload_json']!,
          _chapterPayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterPayloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('downloaded_pages')) {
      context.handle(
        _downloadedPagesMeta,
        downloadedPages.isAcceptableOrUnknown(
          data['downloaded_pages']!,
          _downloadedPagesMeta,
        ),
      );
    }
    if (data.containsKey('total_pages')) {
      context.handle(
        _totalPagesMeta,
        totalPages.isAcceptableOrUnknown(data['total_pages']!, _totalPagesMeta),
      );
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('is_protected')) {
      context.handle(
        _isProtectedMeta,
        isProtected.isAcceptableOrUnknown(
          data['is_protected']!,
          _isProtectedMeta,
        ),
      );
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {taskId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {anilistMangaId, chapterId},
  ];
  @override
  DownloadTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadTaskRow(
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      )!,
      sourceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_index'],
      )!,
      chapterPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      downloadedPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_pages'],
      )!,
      totalPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pages'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      isProtected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_protected'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queued_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DownloadTasksTable createAlias(String alias) {
    return $DownloadTasksTable(attachedDatabase, alias);
  }
}

class DownloadTaskRow extends DataClass implements Insertable<DownloadTaskRow> {
  final String taskId;
  final int anilistMangaId;
  final String sourceId;
  final String chapterId;
  final String chapterTitle;
  final int sourceIndex;
  final String chapterPayloadJson;
  final String status;
  final double progress;
  final int downloadedPages;
  final int totalPages;
  final String? errorCode;
  final String? errorMessage;
  final bool isProtected;
  final int queuedAt;
  final int updatedAt;
  const DownloadTaskRow({
    required this.taskId,
    required this.anilistMangaId,
    required this.sourceId,
    required this.chapterId,
    required this.chapterTitle,
    required this.sourceIndex,
    required this.chapterPayloadJson,
    required this.status,
    required this.progress,
    required this.downloadedPages,
    required this.totalPages,
    this.errorCode,
    this.errorMessage,
    required this.isProtected,
    required this.queuedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['task_id'] = Variable<String>(taskId);
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['source_id'] = Variable<String>(sourceId);
    map['chapter_id'] = Variable<String>(chapterId);
    map['chapter_title'] = Variable<String>(chapterTitle);
    map['source_index'] = Variable<int>(sourceIndex);
    map['chapter_payload_json'] = Variable<String>(chapterPayloadJson);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    map['downloaded_pages'] = Variable<int>(downloadedPages);
    map['total_pages'] = Variable<int>(totalPages);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['is_protected'] = Variable<bool>(isProtected);
    map['queued_at'] = Variable<int>(queuedAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DownloadTasksCompanion toCompanion(bool nullToAbsent) {
    return DownloadTasksCompanion(
      taskId: Value(taskId),
      anilistMangaId: Value(anilistMangaId),
      sourceId: Value(sourceId),
      chapterId: Value(chapterId),
      chapterTitle: Value(chapterTitle),
      sourceIndex: Value(sourceIndex),
      chapterPayloadJson: Value(chapterPayloadJson),
      status: Value(status),
      progress: Value(progress),
      downloadedPages: Value(downloadedPages),
      totalPages: Value(totalPages),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      isProtected: Value(isProtected),
      queuedAt: Value(queuedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DownloadTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadTaskRow(
      taskId: serializer.fromJson<String>(json['taskId']),
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      chapterTitle: serializer.fromJson<String>(json['chapterTitle']),
      sourceIndex: serializer.fromJson<int>(json['sourceIndex']),
      chapterPayloadJson: serializer.fromJson<String>(
        json['chapterPayloadJson'],
      ),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      downloadedPages: serializer.fromJson<int>(json['downloadedPages']),
      totalPages: serializer.fromJson<int>(json['totalPages']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      isProtected: serializer.fromJson<bool>(json['isProtected']),
      queuedAt: serializer.fromJson<int>(json['queuedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'taskId': serializer.toJson<String>(taskId),
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'sourceId': serializer.toJson<String>(sourceId),
      'chapterId': serializer.toJson<String>(chapterId),
      'chapterTitle': serializer.toJson<String>(chapterTitle),
      'sourceIndex': serializer.toJson<int>(sourceIndex),
      'chapterPayloadJson': serializer.toJson<String>(chapterPayloadJson),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'downloadedPages': serializer.toJson<int>(downloadedPages),
      'totalPages': serializer.toJson<int>(totalPages),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'isProtected': serializer.toJson<bool>(isProtected),
      'queuedAt': serializer.toJson<int>(queuedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DownloadTaskRow copyWith({
    String? taskId,
    int? anilistMangaId,
    String? sourceId,
    String? chapterId,
    String? chapterTitle,
    int? sourceIndex,
    String? chapterPayloadJson,
    String? status,
    double? progress,
    int? downloadedPages,
    int? totalPages,
    Value<String?> errorCode = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    bool? isProtected,
    int? queuedAt,
    int? updatedAt,
  }) => DownloadTaskRow(
    taskId: taskId ?? this.taskId,
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    sourceId: sourceId ?? this.sourceId,
    chapterId: chapterId ?? this.chapterId,
    chapterTitle: chapterTitle ?? this.chapterTitle,
    sourceIndex: sourceIndex ?? this.sourceIndex,
    chapterPayloadJson: chapterPayloadJson ?? this.chapterPayloadJson,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    downloadedPages: downloadedPages ?? this.downloadedPages,
    totalPages: totalPages ?? this.totalPages,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    isProtected: isProtected ?? this.isProtected,
    queuedAt: queuedAt ?? this.queuedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DownloadTaskRow copyWithCompanion(DownloadTasksCompanion data) {
    return DownloadTaskRow(
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      sourceIndex: data.sourceIndex.present
          ? data.sourceIndex.value
          : this.sourceIndex,
      chapterPayloadJson: data.chapterPayloadJson.present
          ? data.chapterPayloadJson.value
          : this.chapterPayloadJson,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      downloadedPages: data.downloadedPages.present
          ? data.downloadedPages.value
          : this.downloadedPages,
      totalPages: data.totalPages.present
          ? data.totalPages.value
          : this.totalPages,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      isProtected: data.isProtected.present
          ? data.isProtected.value
          : this.isProtected,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTaskRow(')
          ..write('taskId: $taskId, ')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('sourceIndex: $sourceIndex, ')
          ..write('chapterPayloadJson: $chapterPayloadJson, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('downloadedPages: $downloadedPages, ')
          ..write('totalPages: $totalPages, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('isProtected: $isProtected, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    taskId,
    anilistMangaId,
    sourceId,
    chapterId,
    chapterTitle,
    sourceIndex,
    chapterPayloadJson,
    status,
    progress,
    downloadedPages,
    totalPages,
    errorCode,
    errorMessage,
    isProtected,
    queuedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadTaskRow &&
          other.taskId == this.taskId &&
          other.anilistMangaId == this.anilistMangaId &&
          other.sourceId == this.sourceId &&
          other.chapterId == this.chapterId &&
          other.chapterTitle == this.chapterTitle &&
          other.sourceIndex == this.sourceIndex &&
          other.chapterPayloadJson == this.chapterPayloadJson &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.downloadedPages == this.downloadedPages &&
          other.totalPages == this.totalPages &&
          other.errorCode == this.errorCode &&
          other.errorMessage == this.errorMessage &&
          other.isProtected == this.isProtected &&
          other.queuedAt == this.queuedAt &&
          other.updatedAt == this.updatedAt);
}

class DownloadTasksCompanion extends UpdateCompanion<DownloadTaskRow> {
  final Value<String> taskId;
  final Value<int> anilistMangaId;
  final Value<String> sourceId;
  final Value<String> chapterId;
  final Value<String> chapterTitle;
  final Value<int> sourceIndex;
  final Value<String> chapterPayloadJson;
  final Value<String> status;
  final Value<double> progress;
  final Value<int> downloadedPages;
  final Value<int> totalPages;
  final Value<String?> errorCode;
  final Value<String?> errorMessage;
  final Value<bool> isProtected;
  final Value<int> queuedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DownloadTasksCompanion({
    this.taskId = const Value.absent(),
    this.anilistMangaId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.sourceIndex = const Value.absent(),
    this.chapterPayloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.downloadedPages = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadTasksCompanion.insert({
    required String taskId,
    required int anilistMangaId,
    required String sourceId,
    required String chapterId,
    required String chapterTitle,
    this.sourceIndex = const Value.absent(),
    required String chapterPayloadJson,
    required String status,
    this.progress = const Value.absent(),
    this.downloadedPages = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.isProtected = const Value.absent(),
    required int queuedAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : taskId = Value(taskId),
       anilistMangaId = Value(anilistMangaId),
       sourceId = Value(sourceId),
       chapterId = Value(chapterId),
       chapterTitle = Value(chapterTitle),
       chapterPayloadJson = Value(chapterPayloadJson),
       status = Value(status),
       queuedAt = Value(queuedAt),
       updatedAt = Value(updatedAt);
  static Insertable<DownloadTaskRow> custom({
    Expression<String>? taskId,
    Expression<int>? anilistMangaId,
    Expression<String>? sourceId,
    Expression<String>? chapterId,
    Expression<String>? chapterTitle,
    Expression<int>? sourceIndex,
    Expression<String>? chapterPayloadJson,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<int>? downloadedPages,
    Expression<int>? totalPages,
    Expression<String>? errorCode,
    Expression<String>? errorMessage,
    Expression<bool>? isProtected,
    Expression<int>? queuedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (taskId != null) 'task_id': taskId,
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (sourceId != null) 'source_id': sourceId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (sourceIndex != null) 'source_index': sourceIndex,
      if (chapterPayloadJson != null)
        'chapter_payload_json': chapterPayloadJson,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (downloadedPages != null) 'downloaded_pages': downloadedPages,
      if (totalPages != null) 'total_pages': totalPages,
      if (errorCode != null) 'error_code': errorCode,
      if (errorMessage != null) 'error_message': errorMessage,
      if (isProtected != null) 'is_protected': isProtected,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadTasksCompanion copyWith({
    Value<String>? taskId,
    Value<int>? anilistMangaId,
    Value<String>? sourceId,
    Value<String>? chapterId,
    Value<String>? chapterTitle,
    Value<int>? sourceIndex,
    Value<String>? chapterPayloadJson,
    Value<String>? status,
    Value<double>? progress,
    Value<int>? downloadedPages,
    Value<int>? totalPages,
    Value<String?>? errorCode,
    Value<String?>? errorMessage,
    Value<bool>? isProtected,
    Value<int>? queuedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DownloadTasksCompanion(
      taskId: taskId ?? this.taskId,
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      sourceId: sourceId ?? this.sourceId,
      chapterId: chapterId ?? this.chapterId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      sourceIndex: sourceIndex ?? this.sourceIndex,
      chapterPayloadJson: chapterPayloadJson ?? this.chapterPayloadJson,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      downloadedPages: downloadedPages ?? this.downloadedPages,
      totalPages: totalPages ?? this.totalPages,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
      isProtected: isProtected ?? this.isProtected,
      queuedAt: queuedAt ?? this.queuedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (sourceIndex.present) {
      map['source_index'] = Variable<int>(sourceIndex.value);
    }
    if (chapterPayloadJson.present) {
      map['chapter_payload_json'] = Variable<String>(chapterPayloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (downloadedPages.present) {
      map['downloaded_pages'] = Variable<int>(downloadedPages.value);
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (isProtected.present) {
      map['is_protected'] = Variable<bool>(isProtected.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<int>(queuedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadTasksCompanion(')
          ..write('taskId: $taskId, ')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('sourceIndex: $sourceIndex, ')
          ..write('chapterPayloadJson: $chapterPayloadJson, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('downloadedPages: $downloadedPages, ')
          ..write('totalPages: $totalPages, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('isProtected: $isProtected, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadedChaptersTable extends DownloadedChapters
    with TableInfo<$DownloadedChaptersTable, DownloadedChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadedChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_configurations (source_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIndexMeta = const VerificationMeta(
    'sourceIndex',
  );
  @override
  late final GeneratedColumn<int> sourceIndex = GeneratedColumn<int>(
    'source_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pageUrlsJsonMeta = const VerificationMeta(
    'pageUrlsJson',
  );
  @override
  late final GeneratedColumn<String> pageUrlsJson = GeneratedColumn<String>(
    'page_urls_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _expectedPagesMeta = const VerificationMeta(
    'expectedPages',
  );
  @override
  late final GeneratedColumn<int> expectedPages = GeneratedColumn<int>(
    'expected_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presentPagesMeta = const VerificationMeta(
    'presentPages',
  );
  @override
  late final GeneratedColumn<int> presentPages = GeneratedColumn<int>(
    'present_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSizeBytesMeta = const VerificationMeta(
    'totalSizeBytes',
  );
  @override
  late final GeneratedColumn<int> totalSizeBytes = GeneratedColumn<int>(
    'total_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _manifestStatusMeta = const VerificationMeta(
    'manifestStatus',
  );
  @override
  late final GeneratedColumn<String> manifestStatus = GeneratedColumn<String>(
    'manifest_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isProtectedMeta = const VerificationMeta(
    'isProtected',
  );
  @override
  late final GeneratedColumn<bool> isProtected = GeneratedColumn<bool>(
    'is_protected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_protected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<int> downloadedAt = GeneratedColumn<int>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAccessedAtMeta = const VerificationMeta(
    'lastAccessedAt',
  );
  @override
  late final GeneratedColumn<int> lastAccessedAt = GeneratedColumn<int>(
    'last_accessed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    chapterId,
    sourceId,
    chapterTitle,
    sourceIndex,
    pageUrlsJson,
    headersJson,
    expectedPages,
    presentPages,
    totalSizeBytes,
    manifestStatus,
    isProtected,
    downloadedAt,
    lastAccessedAt,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloaded_chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadedChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistMangaIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterTitleMeta);
    }
    if (data.containsKey('source_index')) {
      context.handle(
        _sourceIndexMeta,
        sourceIndex.isAcceptableOrUnknown(
          data['source_index']!,
          _sourceIndexMeta,
        ),
      );
    }
    if (data.containsKey('page_urls_json')) {
      context.handle(
        _pageUrlsJsonMeta,
        pageUrlsJson.isAcceptableOrUnknown(
          data['page_urls_json']!,
          _pageUrlsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pageUrlsJsonMeta);
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    if (data.containsKey('expected_pages')) {
      context.handle(
        _expectedPagesMeta,
        expectedPages.isAcceptableOrUnknown(
          data['expected_pages']!,
          _expectedPagesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedPagesMeta);
    }
    if (data.containsKey('present_pages')) {
      context.handle(
        _presentPagesMeta,
        presentPages.isAcceptableOrUnknown(
          data['present_pages']!,
          _presentPagesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_presentPagesMeta);
    }
    if (data.containsKey('total_size_bytes')) {
      context.handle(
        _totalSizeBytesMeta,
        totalSizeBytes.isAcceptableOrUnknown(
          data['total_size_bytes']!,
          _totalSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('manifest_status')) {
      context.handle(
        _manifestStatusMeta,
        manifestStatus.isAcceptableOrUnknown(
          data['manifest_status']!,
          _manifestStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manifestStatusMeta);
    }
    if (data.containsKey('is_protected')) {
      context.handle(
        _isProtectedMeta,
        isProtected.isAcceptableOrUnknown(
          data['is_protected']!,
          _isProtectedMeta,
        ),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    if (data.containsKey('last_accessed_at')) {
      context.handle(
        _lastAccessedAtMeta,
        lastAccessedAt.isAcceptableOrUnknown(
          data['last_accessed_at']!,
          _lastAccessedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedAtMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId, chapterId};
  @override
  DownloadedChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadedChapterRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      )!,
      sourceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_index'],
      )!,
      pageUrlsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_urls_json'],
      )!,
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      )!,
      expectedPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_pages'],
      )!,
      presentPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}present_pages'],
      )!,
      totalSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_size_bytes'],
      )!,
      manifestStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_status'],
      )!,
      isProtected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_protected'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_at'],
      )!,
      lastAccessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_accessed_at'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $DownloadedChaptersTable createAlias(String alias) {
    return $DownloadedChaptersTable(attachedDatabase, alias);
  }
}

class DownloadedChapterRow extends DataClass
    implements Insertable<DownloadedChapterRow> {
  final int anilistMangaId;
  final String chapterId;
  final String sourceId;
  final String chapterTitle;
  final int sourceIndex;
  final String pageUrlsJson;
  final String headersJson;
  final int expectedPages;
  final int presentPages;
  final int totalSizeBytes;
  final String manifestStatus;
  final bool isProtected;
  final int downloadedAt;
  final int lastAccessedAt;
  final int schemaVersion;
  const DownloadedChapterRow({
    required this.anilistMangaId,
    required this.chapterId,
    required this.sourceId,
    required this.chapterTitle,
    required this.sourceIndex,
    required this.pageUrlsJson,
    required this.headersJson,
    required this.expectedPages,
    required this.presentPages,
    required this.totalSizeBytes,
    required this.manifestStatus,
    required this.isProtected,
    required this.downloadedAt,
    required this.lastAccessedAt,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['chapter_id'] = Variable<String>(chapterId);
    map['source_id'] = Variable<String>(sourceId);
    map['chapter_title'] = Variable<String>(chapterTitle);
    map['source_index'] = Variable<int>(sourceIndex);
    map['page_urls_json'] = Variable<String>(pageUrlsJson);
    map['headers_json'] = Variable<String>(headersJson);
    map['expected_pages'] = Variable<int>(expectedPages);
    map['present_pages'] = Variable<int>(presentPages);
    map['total_size_bytes'] = Variable<int>(totalSizeBytes);
    map['manifest_status'] = Variable<String>(manifestStatus);
    map['is_protected'] = Variable<bool>(isProtected);
    map['downloaded_at'] = Variable<int>(downloadedAt);
    map['last_accessed_at'] = Variable<int>(lastAccessedAt);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  DownloadedChaptersCompanion toCompanion(bool nullToAbsent) {
    return DownloadedChaptersCompanion(
      anilistMangaId: Value(anilistMangaId),
      chapterId: Value(chapterId),
      sourceId: Value(sourceId),
      chapterTitle: Value(chapterTitle),
      sourceIndex: Value(sourceIndex),
      pageUrlsJson: Value(pageUrlsJson),
      headersJson: Value(headersJson),
      expectedPages: Value(expectedPages),
      presentPages: Value(presentPages),
      totalSizeBytes: Value(totalSizeBytes),
      manifestStatus: Value(manifestStatus),
      isProtected: Value(isProtected),
      downloadedAt: Value(downloadedAt),
      lastAccessedAt: Value(lastAccessedAt),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory DownloadedChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadedChapterRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      chapterTitle: serializer.fromJson<String>(json['chapterTitle']),
      sourceIndex: serializer.fromJson<int>(json['sourceIndex']),
      pageUrlsJson: serializer.fromJson<String>(json['pageUrlsJson']),
      headersJson: serializer.fromJson<String>(json['headersJson']),
      expectedPages: serializer.fromJson<int>(json['expectedPages']),
      presentPages: serializer.fromJson<int>(json['presentPages']),
      totalSizeBytes: serializer.fromJson<int>(json['totalSizeBytes']),
      manifestStatus: serializer.fromJson<String>(json['manifestStatus']),
      isProtected: serializer.fromJson<bool>(json['isProtected']),
      downloadedAt: serializer.fromJson<int>(json['downloadedAt']),
      lastAccessedAt: serializer.fromJson<int>(json['lastAccessedAt']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'chapterId': serializer.toJson<String>(chapterId),
      'sourceId': serializer.toJson<String>(sourceId),
      'chapterTitle': serializer.toJson<String>(chapterTitle),
      'sourceIndex': serializer.toJson<int>(sourceIndex),
      'pageUrlsJson': serializer.toJson<String>(pageUrlsJson),
      'headersJson': serializer.toJson<String>(headersJson),
      'expectedPages': serializer.toJson<int>(expectedPages),
      'presentPages': serializer.toJson<int>(presentPages),
      'totalSizeBytes': serializer.toJson<int>(totalSizeBytes),
      'manifestStatus': serializer.toJson<String>(manifestStatus),
      'isProtected': serializer.toJson<bool>(isProtected),
      'downloadedAt': serializer.toJson<int>(downloadedAt),
      'lastAccessedAt': serializer.toJson<int>(lastAccessedAt),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  DownloadedChapterRow copyWith({
    int? anilistMangaId,
    String? chapterId,
    String? sourceId,
    String? chapterTitle,
    int? sourceIndex,
    String? pageUrlsJson,
    String? headersJson,
    int? expectedPages,
    int? presentPages,
    int? totalSizeBytes,
    String? manifestStatus,
    bool? isProtected,
    int? downloadedAt,
    int? lastAccessedAt,
    int? schemaVersion,
  }) => DownloadedChapterRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    chapterId: chapterId ?? this.chapterId,
    sourceId: sourceId ?? this.sourceId,
    chapterTitle: chapterTitle ?? this.chapterTitle,
    sourceIndex: sourceIndex ?? this.sourceIndex,
    pageUrlsJson: pageUrlsJson ?? this.pageUrlsJson,
    headersJson: headersJson ?? this.headersJson,
    expectedPages: expectedPages ?? this.expectedPages,
    presentPages: presentPages ?? this.presentPages,
    totalSizeBytes: totalSizeBytes ?? this.totalSizeBytes,
    manifestStatus: manifestStatus ?? this.manifestStatus,
    isProtected: isProtected ?? this.isProtected,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  DownloadedChapterRow copyWithCompanion(DownloadedChaptersCompanion data) {
    return DownloadedChapterRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      sourceIndex: data.sourceIndex.present
          ? data.sourceIndex.value
          : this.sourceIndex,
      pageUrlsJson: data.pageUrlsJson.present
          ? data.pageUrlsJson.value
          : this.pageUrlsJson,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
      expectedPages: data.expectedPages.present
          ? data.expectedPages.value
          : this.expectedPages,
      presentPages: data.presentPages.present
          ? data.presentPages.value
          : this.presentPages,
      totalSizeBytes: data.totalSizeBytes.present
          ? data.totalSizeBytes.value
          : this.totalSizeBytes,
      manifestStatus: data.manifestStatus.present
          ? data.manifestStatus.value
          : this.manifestStatus,
      isProtected: data.isProtected.present
          ? data.isProtected.value
          : this.isProtected,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
      lastAccessedAt: data.lastAccessedAt.present
          ? data.lastAccessedAt.value
          : this.lastAccessedAt,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedChapterRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('sourceIndex: $sourceIndex, ')
          ..write('pageUrlsJson: $pageUrlsJson, ')
          ..write('headersJson: $headersJson, ')
          ..write('expectedPages: $expectedPages, ')
          ..write('presentPages: $presentPages, ')
          ..write('totalSizeBytes: $totalSizeBytes, ')
          ..write('manifestStatus: $manifestStatus, ')
          ..write('isProtected: $isProtected, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    chapterId,
    sourceId,
    chapterTitle,
    sourceIndex,
    pageUrlsJson,
    headersJson,
    expectedPages,
    presentPages,
    totalSizeBytes,
    manifestStatus,
    isProtected,
    downloadedAt,
    lastAccessedAt,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadedChapterRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.chapterId == this.chapterId &&
          other.sourceId == this.sourceId &&
          other.chapterTitle == this.chapterTitle &&
          other.sourceIndex == this.sourceIndex &&
          other.pageUrlsJson == this.pageUrlsJson &&
          other.headersJson == this.headersJson &&
          other.expectedPages == this.expectedPages &&
          other.presentPages == this.presentPages &&
          other.totalSizeBytes == this.totalSizeBytes &&
          other.manifestStatus == this.manifestStatus &&
          other.isProtected == this.isProtected &&
          other.downloadedAt == this.downloadedAt &&
          other.lastAccessedAt == this.lastAccessedAt &&
          other.schemaVersion == this.schemaVersion);
}

class DownloadedChaptersCompanion
    extends UpdateCompanion<DownloadedChapterRow> {
  final Value<int> anilistMangaId;
  final Value<String> chapterId;
  final Value<String> sourceId;
  final Value<String> chapterTitle;
  final Value<int> sourceIndex;
  final Value<String> pageUrlsJson;
  final Value<String> headersJson;
  final Value<int> expectedPages;
  final Value<int> presentPages;
  final Value<int> totalSizeBytes;
  final Value<String> manifestStatus;
  final Value<bool> isProtected;
  final Value<int> downloadedAt;
  final Value<int> lastAccessedAt;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const DownloadedChaptersCompanion({
    this.anilistMangaId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.sourceIndex = const Value.absent(),
    this.pageUrlsJson = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.expectedPages = const Value.absent(),
    this.presentPages = const Value.absent(),
    this.totalSizeBytes = const Value.absent(),
    this.manifestStatus = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadedChaptersCompanion.insert({
    required int anilistMangaId,
    required String chapterId,
    required String sourceId,
    required String chapterTitle,
    this.sourceIndex = const Value.absent(),
    required String pageUrlsJson,
    this.headersJson = const Value.absent(),
    required int expectedPages,
    required int presentPages,
    this.totalSizeBytes = const Value.absent(),
    required String manifestStatus,
    this.isProtected = const Value.absent(),
    required int downloadedAt,
    required int lastAccessedAt,
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : anilistMangaId = Value(anilistMangaId),
       chapterId = Value(chapterId),
       sourceId = Value(sourceId),
       chapterTitle = Value(chapterTitle),
       pageUrlsJson = Value(pageUrlsJson),
       expectedPages = Value(expectedPages),
       presentPages = Value(presentPages),
       manifestStatus = Value(manifestStatus),
       downloadedAt = Value(downloadedAt),
       lastAccessedAt = Value(lastAccessedAt);
  static Insertable<DownloadedChapterRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? chapterId,
    Expression<String>? sourceId,
    Expression<String>? chapterTitle,
    Expression<int>? sourceIndex,
    Expression<String>? pageUrlsJson,
    Expression<String>? headersJson,
    Expression<int>? expectedPages,
    Expression<int>? presentPages,
    Expression<int>? totalSizeBytes,
    Expression<String>? manifestStatus,
    Expression<bool>? isProtected,
    Expression<int>? downloadedAt,
    Expression<int>? lastAccessedAt,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (sourceId != null) 'source_id': sourceId,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (sourceIndex != null) 'source_index': sourceIndex,
      if (pageUrlsJson != null) 'page_urls_json': pageUrlsJson,
      if (headersJson != null) 'headers_json': headersJson,
      if (expectedPages != null) 'expected_pages': expectedPages,
      if (presentPages != null) 'present_pages': presentPages,
      if (totalSizeBytes != null) 'total_size_bytes': totalSizeBytes,
      if (manifestStatus != null) 'manifest_status': manifestStatus,
      if (isProtected != null) 'is_protected': isProtected,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (lastAccessedAt != null) 'last_accessed_at': lastAccessedAt,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadedChaptersCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? chapterId,
    Value<String>? sourceId,
    Value<String>? chapterTitle,
    Value<int>? sourceIndex,
    Value<String>? pageUrlsJson,
    Value<String>? headersJson,
    Value<int>? expectedPages,
    Value<int>? presentPages,
    Value<int>? totalSizeBytes,
    Value<String>? manifestStatus,
    Value<bool>? isProtected,
    Value<int>? downloadedAt,
    Value<int>? lastAccessedAt,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return DownloadedChaptersCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      chapterId: chapterId ?? this.chapterId,
      sourceId: sourceId ?? this.sourceId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      sourceIndex: sourceIndex ?? this.sourceIndex,
      pageUrlsJson: pageUrlsJson ?? this.pageUrlsJson,
      headersJson: headersJson ?? this.headersJson,
      expectedPages: expectedPages ?? this.expectedPages,
      presentPages: presentPages ?? this.presentPages,
      totalSizeBytes: totalSizeBytes ?? this.totalSizeBytes,
      manifestStatus: manifestStatus ?? this.manifestStatus,
      isProtected: isProtected ?? this.isProtected,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (sourceIndex.present) {
      map['source_index'] = Variable<int>(sourceIndex.value);
    }
    if (pageUrlsJson.present) {
      map['page_urls_json'] = Variable<String>(pageUrlsJson.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (expectedPages.present) {
      map['expected_pages'] = Variable<int>(expectedPages.value);
    }
    if (presentPages.present) {
      map['present_pages'] = Variable<int>(presentPages.value);
    }
    if (totalSizeBytes.present) {
      map['total_size_bytes'] = Variable<int>(totalSizeBytes.value);
    }
    if (manifestStatus.present) {
      map['manifest_status'] = Variable<String>(manifestStatus.value);
    }
    if (isProtected.present) {
      map['is_protected'] = Variable<bool>(isProtected.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<int>(downloadedAt.value);
    }
    if (lastAccessedAt.present) {
      map['last_accessed_at'] = Variable<int>(lastAccessedAt.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedChaptersCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceId: $sourceId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('sourceIndex: $sourceIndex, ')
          ..write('pageUrlsJson: $pageUrlsJson, ')
          ..write('headersJson: $headersJson, ')
          ..write('expectedPages: $expectedPages, ')
          ..write('presentPages: $presentPages, ')
          ..write('totalSizeBytes: $totalSizeBytes, ')
          ..write('manifestStatus: $manifestStatus, ')
          ..write('isProtected: $isProtected, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnilistMediaListCacheTable extends AnilistMediaListCache
    with TableInfo<$AnilistMediaListCacheTable, AnilistMediaListCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnilistMediaListCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _anilistUserIdMeta = const VerificationMeta(
    'anilistUserId',
  );
  @override
  late final GeneratedColumn<int> anilistUserId = GeneratedColumn<int>(
    'anilist_user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repeatCountMeta = const VerificationMeta(
    'repeatCount',
  );
  @override
  late final GeneratedColumn<int> repeatCount = GeneratedColumn<int>(
    'repeat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteUpdatedAtMeta = const VerificationMeta(
    'remoteUpdatedAt',
  );
  @override
  late final GeneratedColumn<int> remoteUpdatedAt = GeneratedColumn<int>(
    'remote_updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    anilistUserId,
    entryId,
    status,
    progress,
    repeatCount,
    remoteUpdatedAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anilist_media_list_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnilistMediaListCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('anilist_user_id')) {
      context.handle(
        _anilistUserIdMeta,
        anilistUserId.isAcceptableOrUnknown(
          data['anilist_user_id']!,
          _anilistUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistUserIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('repeat_count')) {
      context.handle(
        _repeatCountMeta,
        repeatCount.isAcceptableOrUnknown(
          data['repeat_count']!,
          _repeatCountMeta,
        ),
      );
    }
    if (data.containsKey('remote_updated_at')) {
      context.handle(
        _remoteUpdatedAtMeta,
        remoteUpdatedAt.isAcceptableOrUnknown(
          data['remote_updated_at']!,
          _remoteUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  AnilistMediaListCacheRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnilistMediaListCacheRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      anilistUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_user_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      repeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_count'],
      )!,
      remoteUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_updated_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $AnilistMediaListCacheTable createAlias(String alias) {
    return $AnilistMediaListCacheTable(attachedDatabase, alias);
  }
}

class AnilistMediaListCacheRow extends DataClass
    implements Insertable<AnilistMediaListCacheRow> {
  final int anilistMangaId;
  final int anilistUserId;
  final int entryId;
  final String status;
  final int progress;
  final int repeatCount;
  final int remoteUpdatedAt;
  final int syncedAt;
  const AnilistMediaListCacheRow({
    required this.anilistMangaId,
    required this.anilistUserId,
    required this.entryId,
    required this.status,
    required this.progress,
    required this.repeatCount,
    required this.remoteUpdatedAt,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['anilist_user_id'] = Variable<int>(anilistUserId);
    map['entry_id'] = Variable<int>(entryId);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<int>(progress);
    map['repeat_count'] = Variable<int>(repeatCount);
    map['remote_updated_at'] = Variable<int>(remoteUpdatedAt);
    map['synced_at'] = Variable<int>(syncedAt);
    return map;
  }

  AnilistMediaListCacheCompanion toCompanion(bool nullToAbsent) {
    return AnilistMediaListCacheCompanion(
      anilistMangaId: Value(anilistMangaId),
      anilistUserId: Value(anilistUserId),
      entryId: Value(entryId),
      status: Value(status),
      progress: Value(progress),
      repeatCount: Value(repeatCount),
      remoteUpdatedAt: Value(remoteUpdatedAt),
      syncedAt: Value(syncedAt),
    );
  }

  factory AnilistMediaListCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnilistMediaListCacheRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      anilistUserId: serializer.fromJson<int>(json['anilistUserId']),
      entryId: serializer.fromJson<int>(json['entryId']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<int>(json['progress']),
      repeatCount: serializer.fromJson<int>(json['repeatCount']),
      remoteUpdatedAt: serializer.fromJson<int>(json['remoteUpdatedAt']),
      syncedAt: serializer.fromJson<int>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'anilistUserId': serializer.toJson<int>(anilistUserId),
      'entryId': serializer.toJson<int>(entryId),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<int>(progress),
      'repeatCount': serializer.toJson<int>(repeatCount),
      'remoteUpdatedAt': serializer.toJson<int>(remoteUpdatedAt),
      'syncedAt': serializer.toJson<int>(syncedAt),
    };
  }

  AnilistMediaListCacheRow copyWith({
    int? anilistMangaId,
    int? anilistUserId,
    int? entryId,
    String? status,
    int? progress,
    int? repeatCount,
    int? remoteUpdatedAt,
    int? syncedAt,
  }) => AnilistMediaListCacheRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    anilistUserId: anilistUserId ?? this.anilistUserId,
    entryId: entryId ?? this.entryId,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    repeatCount: repeatCount ?? this.repeatCount,
    remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  AnilistMediaListCacheRow copyWithCompanion(
    AnilistMediaListCacheCompanion data,
  ) {
    return AnilistMediaListCacheRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      anilistUserId: data.anilistUserId.present
          ? data.anilistUserId.value
          : this.anilistUserId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      repeatCount: data.repeatCount.present
          ? data.repeatCount.value
          : this.repeatCount,
      remoteUpdatedAt: data.remoteUpdatedAt.present
          ? data.remoteUpdatedAt.value
          : this.remoteUpdatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnilistMediaListCacheRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('anilistUserId: $anilistUserId, ')
          ..write('entryId: $entryId, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    anilistUserId,
    entryId,
    status,
    progress,
    repeatCount,
    remoteUpdatedAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnilistMediaListCacheRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.anilistUserId == this.anilistUserId &&
          other.entryId == this.entryId &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.repeatCount == this.repeatCount &&
          other.remoteUpdatedAt == this.remoteUpdatedAt &&
          other.syncedAt == this.syncedAt);
}

class AnilistMediaListCacheCompanion
    extends UpdateCompanion<AnilistMediaListCacheRow> {
  final Value<int> anilistMangaId;
  final Value<int> anilistUserId;
  final Value<int> entryId;
  final Value<String> status;
  final Value<int> progress;
  final Value<int> repeatCount;
  final Value<int> remoteUpdatedAt;
  final Value<int> syncedAt;
  const AnilistMediaListCacheCompanion({
    this.anilistMangaId = const Value.absent(),
    this.anilistUserId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.remoteUpdatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
  });
  AnilistMediaListCacheCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required int anilistUserId,
    required int entryId,
    required String status,
    this.progress = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.remoteUpdatedAt = const Value.absent(),
    required int syncedAt,
  }) : anilistUserId = Value(anilistUserId),
       entryId = Value(entryId),
       status = Value(status),
       syncedAt = Value(syncedAt);
  static Insertable<AnilistMediaListCacheRow> custom({
    Expression<int>? anilistMangaId,
    Expression<int>? anilistUserId,
    Expression<int>? entryId,
    Expression<String>? status,
    Expression<int>? progress,
    Expression<int>? repeatCount,
    Expression<int>? remoteUpdatedAt,
    Expression<int>? syncedAt,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (anilistUserId != null) 'anilist_user_id': anilistUserId,
      if (entryId != null) 'entry_id': entryId,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (repeatCount != null) 'repeat_count': repeatCount,
      if (remoteUpdatedAt != null) 'remote_updated_at': remoteUpdatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
    });
  }

  AnilistMediaListCacheCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<int>? anilistUserId,
    Value<int>? entryId,
    Value<String>? status,
    Value<int>? progress,
    Value<int>? repeatCount,
    Value<int>? remoteUpdatedAt,
    Value<int>? syncedAt,
  }) {
    return AnilistMediaListCacheCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      anilistUserId: anilistUserId ?? this.anilistUserId,
      entryId: entryId ?? this.entryId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      repeatCount: repeatCount ?? this.repeatCount,
      remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (anilistUserId.present) {
      map['anilist_user_id'] = Variable<int>(anilistUserId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (repeatCount.present) {
      map['repeat_count'] = Variable<int>(repeatCount.value);
    }
    if (remoteUpdatedAt.present) {
      map['remote_updated_at'] = Variable<int>(remoteUpdatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnilistMediaListCacheCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('anilistUserId: $anilistUserId, ')
          ..write('entryId: $entryId, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }
}

class $PendingSyncMutationsTable extends PendingSyncMutations
    with TableInfo<$PendingSyncMutationsTable, PendingSyncMutationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSyncMutationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mutationTypeMeta = const VerificationMeta(
    'mutationType',
  );
  @override
  late final GeneratedColumn<String> mutationType = GeneratedColumn<String>(
    'mutation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queueStatusMeta = const VerificationMeta(
    'queueStatus',
  );
  @override
  late final GeneratedColumn<String> queueStatus = GeneratedColumn<String>(
    'queue_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryAtMeta = const VerificationMeta(
    'nextRetryAt',
  );
  @override
  late final GeneratedColumn<int> nextRetryAt = GeneratedColumn<int>(
    'next_retry_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    mutationType,
    payloadJson,
    queueStatus,
    retryCount,
    nextRetryAt,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sync_mutations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSyncMutationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anilistMangaIdMeta);
    }
    if (data.containsKey('mutation_type')) {
      context.handle(
        _mutationTypeMeta,
        mutationType.isAcceptableOrUnknown(
          data['mutation_type']!,
          _mutationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mutationTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('queue_status')) {
      context.handle(
        _queueStatusMeta,
        queueStatus.isAcceptableOrUnknown(
          data['queue_status']!,
          _queueStatusMeta,
        ),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
        _nextRetryAtMeta,
        nextRetryAt.isAcceptableOrUnknown(
          data['next_retry_at']!,
          _nextRetryAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId, mutationType};
  @override
  PendingSyncMutationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSyncMutationRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      mutationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      queueStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue_status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      nextRetryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_retry_at'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PendingSyncMutationsTable createAlias(String alias) {
    return $PendingSyncMutationsTable(attachedDatabase, alias);
  }
}

class PendingSyncMutationRow extends DataClass
    implements Insertable<PendingSyncMutationRow> {
  final int anilistMangaId;
  final String mutationType;
  final String payloadJson;
  final String queueStatus;
  final int retryCount;
  final int nextRetryAt;
  final String? lastError;
  final int createdAt;
  final int updatedAt;
  const PendingSyncMutationRow({
    required this.anilistMangaId,
    required this.mutationType,
    required this.payloadJson,
    required this.queueStatus,
    required this.retryCount,
    required this.nextRetryAt,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['mutation_type'] = Variable<String>(mutationType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['queue_status'] = Variable<String>(queueStatus);
    map['retry_count'] = Variable<int>(retryCount);
    map['next_retry_at'] = Variable<int>(nextRetryAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PendingSyncMutationsCompanion toCompanion(bool nullToAbsent) {
    return PendingSyncMutationsCompanion(
      anilistMangaId: Value(anilistMangaId),
      mutationType: Value(mutationType),
      payloadJson: Value(payloadJson),
      queueStatus: Value(queueStatus),
      retryCount: Value(retryCount),
      nextRetryAt: Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PendingSyncMutationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSyncMutationRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      mutationType: serializer.fromJson<String>(json['mutationType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      queueStatus: serializer.fromJson<String>(json['queueStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<int>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'mutationType': serializer.toJson<String>(mutationType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'queueStatus': serializer.toJson<String>(queueStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<int>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PendingSyncMutationRow copyWith({
    int? anilistMangaId,
    String? mutationType,
    String? payloadJson,
    String? queueStatus,
    int? retryCount,
    int? nextRetryAt,
    Value<String?> lastError = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => PendingSyncMutationRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    mutationType: mutationType ?? this.mutationType,
    payloadJson: payloadJson ?? this.payloadJson,
    queueStatus: queueStatus ?? this.queueStatus,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAt: nextRetryAt ?? this.nextRetryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PendingSyncMutationRow copyWithCompanion(PendingSyncMutationsCompanion data) {
    return PendingSyncMutationRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      mutationType: data.mutationType.present
          ? data.mutationType.value
          : this.mutationType,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      queueStatus: data.queueStatus.present
          ? data.queueStatus.value
          : this.queueStatus,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      nextRetryAt: data.nextRetryAt.present
          ? data.nextRetryAt.value
          : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncMutationRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('mutationType: $mutationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('queueStatus: $queueStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    mutationType,
    payloadJson,
    queueStatus,
    retryCount,
    nextRetryAt,
    lastError,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSyncMutationRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.mutationType == this.mutationType &&
          other.payloadJson == this.payloadJson &&
          other.queueStatus == this.queueStatus &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PendingSyncMutationsCompanion
    extends UpdateCompanion<PendingSyncMutationRow> {
  final Value<int> anilistMangaId;
  final Value<String> mutationType;
  final Value<String> payloadJson;
  final Value<String> queueStatus;
  final Value<int> retryCount;
  final Value<int> nextRetryAt;
  final Value<String?> lastError;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PendingSyncMutationsCompanion({
    this.anilistMangaId = const Value.absent(),
    this.mutationType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.queueStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSyncMutationsCompanion.insert({
    required int anilistMangaId,
    required String mutationType,
    required String payloadJson,
    this.queueStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : anilistMangaId = Value(anilistMangaId),
       mutationType = Value(mutationType),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PendingSyncMutationRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? mutationType,
    Expression<String>? payloadJson,
    Expression<String>? queueStatus,
    Expression<int>? retryCount,
    Expression<int>? nextRetryAt,
    Expression<String>? lastError,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (mutationType != null) 'mutation_type': mutationType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (queueStatus != null) 'queue_status': queueStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSyncMutationsCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? mutationType,
    Value<String>? payloadJson,
    Value<String>? queueStatus,
    Value<int>? retryCount,
    Value<int>? nextRetryAt,
    Value<String?>? lastError,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PendingSyncMutationsCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      mutationType: mutationType ?? this.mutationType,
      payloadJson: payloadJson ?? this.payloadJson,
      queueStatus: queueStatus ?? this.queueStatus,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (mutationType.present) {
      map['mutation_type'] = Variable<String>(mutationType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (queueStatus.present) {
      map['queue_status'] = Variable<String>(queueStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<int>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncMutationsCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('mutationType: $mutationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('queueStatus: $queueStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChapterUpdateStatesTable extends ChapterUpdateStates
    with TableInfo<$ChapterUpdateStatesTable, ChapterUpdateStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterUpdateStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anilistMangaIdMeta = const VerificationMeta(
    'anilistMangaId',
  );
  @override
  late final GeneratedColumn<int> anilistMangaId = GeneratedColumn<int>(
    'anilist_manga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES mangas (anilist_manga_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastKnownChapterIdMeta =
      const VerificationMeta('lastKnownChapterId');
  @override
  late final GeneratedColumn<String> lastKnownChapterId =
      GeneratedColumn<String>(
        'last_known_chapter_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastKnownNumericNumberMeta =
      const VerificationMeta('lastKnownNumericNumber');
  @override
  late final GeneratedColumn<double> lastKnownNumericNumber =
      GeneratedColumn<double>(
        'last_known_numeric_number',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _knownChapterIdsJsonMeta =
      const VerificationMeta('knownChapterIdsJson');
  @override
  late final GeneratedColumn<String> knownChapterIdsJson =
      GeneratedColumn<String>(
        'known_chapter_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _lastCheckedAtMeta = const VerificationMeta(
    'lastCheckedAt',
  );
  @override
  late final GeneratedColumn<int> lastCheckedAt = GeneratedColumn<int>(
    'last_checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNotifiedAtMeta = const VerificationMeta(
    'lastNotifiedAt',
  );
  @override
  late final GeneratedColumn<int> lastNotifiedAt = GeneratedColumn<int>(
    'last_notified_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    anilistMangaId,
    sourceId,
    lastKnownChapterId,
    lastKnownNumericNumber,
    knownChapterIdsJson,
    lastCheckedAt,
    lastNotifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_update_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterUpdateStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anilist_manga_id')) {
      context.handle(
        _anilistMangaIdMeta,
        anilistMangaId.isAcceptableOrUnknown(
          data['anilist_manga_id']!,
          _anilistMangaIdMeta,
        ),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('last_known_chapter_id')) {
      context.handle(
        _lastKnownChapterIdMeta,
        lastKnownChapterId.isAcceptableOrUnknown(
          data['last_known_chapter_id']!,
          _lastKnownChapterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastKnownChapterIdMeta);
    }
    if (data.containsKey('last_known_numeric_number')) {
      context.handle(
        _lastKnownNumericNumberMeta,
        lastKnownNumericNumber.isAcceptableOrUnknown(
          data['last_known_numeric_number']!,
          _lastKnownNumericNumberMeta,
        ),
      );
    }
    if (data.containsKey('known_chapter_ids_json')) {
      context.handle(
        _knownChapterIdsJsonMeta,
        knownChapterIdsJson.isAcceptableOrUnknown(
          data['known_chapter_ids_json']!,
          _knownChapterIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_checked_at')) {
      context.handle(
        _lastCheckedAtMeta,
        lastCheckedAt.isAcceptableOrUnknown(
          data['last_checked_at']!,
          _lastCheckedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastCheckedAtMeta);
    }
    if (data.containsKey('last_notified_at')) {
      context.handle(
        _lastNotifiedAtMeta,
        lastNotifiedAt.isAcceptableOrUnknown(
          data['last_notified_at']!,
          _lastNotifiedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anilistMangaId};
  @override
  ChapterUpdateStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterUpdateStateRow(
      anilistMangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anilist_manga_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      lastKnownChapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_chapter_id'],
      )!,
      lastKnownNumericNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_known_numeric_number'],
      ),
      knownChapterIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_chapter_ids_json'],
      )!,
      lastCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_checked_at'],
      )!,
      lastNotifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_notified_at'],
      ),
    );
  }

  @override
  $ChapterUpdateStatesTable createAlias(String alias) {
    return $ChapterUpdateStatesTable(attachedDatabase, alias);
  }
}

class ChapterUpdateStateRow extends DataClass
    implements Insertable<ChapterUpdateStateRow> {
  final int anilistMangaId;
  final String sourceId;
  final String lastKnownChapterId;
  final double? lastKnownNumericNumber;
  final String knownChapterIdsJson;
  final int lastCheckedAt;
  final int? lastNotifiedAt;
  const ChapterUpdateStateRow({
    required this.anilistMangaId,
    required this.sourceId,
    required this.lastKnownChapterId,
    this.lastKnownNumericNumber,
    required this.knownChapterIdsJson,
    required this.lastCheckedAt,
    this.lastNotifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anilist_manga_id'] = Variable<int>(anilistMangaId);
    map['source_id'] = Variable<String>(sourceId);
    map['last_known_chapter_id'] = Variable<String>(lastKnownChapterId);
    if (!nullToAbsent || lastKnownNumericNumber != null) {
      map['last_known_numeric_number'] = Variable<double>(
        lastKnownNumericNumber,
      );
    }
    map['known_chapter_ids_json'] = Variable<String>(knownChapterIdsJson);
    map['last_checked_at'] = Variable<int>(lastCheckedAt);
    if (!nullToAbsent || lastNotifiedAt != null) {
      map['last_notified_at'] = Variable<int>(lastNotifiedAt);
    }
    return map;
  }

  ChapterUpdateStatesCompanion toCompanion(bool nullToAbsent) {
    return ChapterUpdateStatesCompanion(
      anilistMangaId: Value(anilistMangaId),
      sourceId: Value(sourceId),
      lastKnownChapterId: Value(lastKnownChapterId),
      lastKnownNumericNumber: lastKnownNumericNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(lastKnownNumericNumber),
      knownChapterIdsJson: Value(knownChapterIdsJson),
      lastCheckedAt: Value(lastCheckedAt),
      lastNotifiedAt: lastNotifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotifiedAt),
    );
  }

  factory ChapterUpdateStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterUpdateStateRow(
      anilistMangaId: serializer.fromJson<int>(json['anilistMangaId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      lastKnownChapterId: serializer.fromJson<String>(
        json['lastKnownChapterId'],
      ),
      lastKnownNumericNumber: serializer.fromJson<double?>(
        json['lastKnownNumericNumber'],
      ),
      knownChapterIdsJson: serializer.fromJson<String>(
        json['knownChapterIdsJson'],
      ),
      lastCheckedAt: serializer.fromJson<int>(json['lastCheckedAt']),
      lastNotifiedAt: serializer.fromJson<int?>(json['lastNotifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anilistMangaId': serializer.toJson<int>(anilistMangaId),
      'sourceId': serializer.toJson<String>(sourceId),
      'lastKnownChapterId': serializer.toJson<String>(lastKnownChapterId),
      'lastKnownNumericNumber': serializer.toJson<double?>(
        lastKnownNumericNumber,
      ),
      'knownChapterIdsJson': serializer.toJson<String>(knownChapterIdsJson),
      'lastCheckedAt': serializer.toJson<int>(lastCheckedAt),
      'lastNotifiedAt': serializer.toJson<int?>(lastNotifiedAt),
    };
  }

  ChapterUpdateStateRow copyWith({
    int? anilistMangaId,
    String? sourceId,
    String? lastKnownChapterId,
    Value<double?> lastKnownNumericNumber = const Value.absent(),
    String? knownChapterIdsJson,
    int? lastCheckedAt,
    Value<int?> lastNotifiedAt = const Value.absent(),
  }) => ChapterUpdateStateRow(
    anilistMangaId: anilistMangaId ?? this.anilistMangaId,
    sourceId: sourceId ?? this.sourceId,
    lastKnownChapterId: lastKnownChapterId ?? this.lastKnownChapterId,
    lastKnownNumericNumber: lastKnownNumericNumber.present
        ? lastKnownNumericNumber.value
        : this.lastKnownNumericNumber,
    knownChapterIdsJson: knownChapterIdsJson ?? this.knownChapterIdsJson,
    lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    lastNotifiedAt: lastNotifiedAt.present
        ? lastNotifiedAt.value
        : this.lastNotifiedAt,
  );
  ChapterUpdateStateRow copyWithCompanion(ChapterUpdateStatesCompanion data) {
    return ChapterUpdateStateRow(
      anilistMangaId: data.anilistMangaId.present
          ? data.anilistMangaId.value
          : this.anilistMangaId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      lastKnownChapterId: data.lastKnownChapterId.present
          ? data.lastKnownChapterId.value
          : this.lastKnownChapterId,
      lastKnownNumericNumber: data.lastKnownNumericNumber.present
          ? data.lastKnownNumericNumber.value
          : this.lastKnownNumericNumber,
      knownChapterIdsJson: data.knownChapterIdsJson.present
          ? data.knownChapterIdsJson.value
          : this.knownChapterIdsJson,
      lastCheckedAt: data.lastCheckedAt.present
          ? data.lastCheckedAt.value
          : this.lastCheckedAt,
      lastNotifiedAt: data.lastNotifiedAt.present
          ? data.lastNotifiedAt.value
          : this.lastNotifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterUpdateStateRow(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('lastKnownChapterId: $lastKnownChapterId, ')
          ..write('lastKnownNumericNumber: $lastKnownNumericNumber, ')
          ..write('knownChapterIdsJson: $knownChapterIdsJson, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastNotifiedAt: $lastNotifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    anilistMangaId,
    sourceId,
    lastKnownChapterId,
    lastKnownNumericNumber,
    knownChapterIdsJson,
    lastCheckedAt,
    lastNotifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterUpdateStateRow &&
          other.anilistMangaId == this.anilistMangaId &&
          other.sourceId == this.sourceId &&
          other.lastKnownChapterId == this.lastKnownChapterId &&
          other.lastKnownNumericNumber == this.lastKnownNumericNumber &&
          other.knownChapterIdsJson == this.knownChapterIdsJson &&
          other.lastCheckedAt == this.lastCheckedAt &&
          other.lastNotifiedAt == this.lastNotifiedAt);
}

class ChapterUpdateStatesCompanion
    extends UpdateCompanion<ChapterUpdateStateRow> {
  final Value<int> anilistMangaId;
  final Value<String> sourceId;
  final Value<String> lastKnownChapterId;
  final Value<double?> lastKnownNumericNumber;
  final Value<String> knownChapterIdsJson;
  final Value<int> lastCheckedAt;
  final Value<int?> lastNotifiedAt;
  const ChapterUpdateStatesCompanion({
    this.anilistMangaId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.lastKnownChapterId = const Value.absent(),
    this.lastKnownNumericNumber = const Value.absent(),
    this.knownChapterIdsJson = const Value.absent(),
    this.lastCheckedAt = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
  });
  ChapterUpdateStatesCompanion.insert({
    this.anilistMangaId = const Value.absent(),
    required String sourceId,
    required String lastKnownChapterId,
    this.lastKnownNumericNumber = const Value.absent(),
    this.knownChapterIdsJson = const Value.absent(),
    required int lastCheckedAt,
    this.lastNotifiedAt = const Value.absent(),
  }) : sourceId = Value(sourceId),
       lastKnownChapterId = Value(lastKnownChapterId),
       lastCheckedAt = Value(lastCheckedAt);
  static Insertable<ChapterUpdateStateRow> custom({
    Expression<int>? anilistMangaId,
    Expression<String>? sourceId,
    Expression<String>? lastKnownChapterId,
    Expression<double>? lastKnownNumericNumber,
    Expression<String>? knownChapterIdsJson,
    Expression<int>? lastCheckedAt,
    Expression<int>? lastNotifiedAt,
  }) {
    return RawValuesInsertable({
      if (anilistMangaId != null) 'anilist_manga_id': anilistMangaId,
      if (sourceId != null) 'source_id': sourceId,
      if (lastKnownChapterId != null)
        'last_known_chapter_id': lastKnownChapterId,
      if (lastKnownNumericNumber != null)
        'last_known_numeric_number': lastKnownNumericNumber,
      if (knownChapterIdsJson != null)
        'known_chapter_ids_json': knownChapterIdsJson,
      if (lastCheckedAt != null) 'last_checked_at': lastCheckedAt,
      if (lastNotifiedAt != null) 'last_notified_at': lastNotifiedAt,
    });
  }

  ChapterUpdateStatesCompanion copyWith({
    Value<int>? anilistMangaId,
    Value<String>? sourceId,
    Value<String>? lastKnownChapterId,
    Value<double?>? lastKnownNumericNumber,
    Value<String>? knownChapterIdsJson,
    Value<int>? lastCheckedAt,
    Value<int?>? lastNotifiedAt,
  }) {
    return ChapterUpdateStatesCompanion(
      anilistMangaId: anilistMangaId ?? this.anilistMangaId,
      sourceId: sourceId ?? this.sourceId,
      lastKnownChapterId: lastKnownChapterId ?? this.lastKnownChapterId,
      lastKnownNumericNumber:
          lastKnownNumericNumber ?? this.lastKnownNumericNumber,
      knownChapterIdsJson: knownChapterIdsJson ?? this.knownChapterIdsJson,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anilistMangaId.present) {
      map['anilist_manga_id'] = Variable<int>(anilistMangaId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (lastKnownChapterId.present) {
      map['last_known_chapter_id'] = Variable<String>(lastKnownChapterId.value);
    }
    if (lastKnownNumericNumber.present) {
      map['last_known_numeric_number'] = Variable<double>(
        lastKnownNumericNumber.value,
      );
    }
    if (knownChapterIdsJson.present) {
      map['known_chapter_ids_json'] = Variable<String>(
        knownChapterIdsJson.value,
      );
    }
    if (lastCheckedAt.present) {
      map['last_checked_at'] = Variable<int>(lastCheckedAt.value);
    }
    if (lastNotifiedAt.present) {
      map['last_notified_at'] = Variable<int>(lastNotifiedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterUpdateStatesCompanion(')
          ..write('anilistMangaId: $anilistMangaId, ')
          ..write('sourceId: $sourceId, ')
          ..write('lastKnownChapterId: $lastKnownChapterId, ')
          ..write('lastKnownNumericNumber: $lastKnownNumericNumber, ')
          ..write('knownChapterIdsJson: $knownChapterIdsJson, ')
          ..write('lastCheckedAt: $lastCheckedAt, ')
          ..write('lastNotifiedAt: $lastNotifiedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingKeyMeta = const VerificationMeta(
    'settingKey',
  );
  @override
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
    'setting_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingValueMeta = const VerificationMeta(
    'settingValue',
  );
  @override
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
    'setting_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_key')) {
      context.handle(
        _settingKeyMeta,
        settingKey.isAcceptableOrUnknown(data['setting_key']!, _settingKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('setting_value')) {
      context.handle(
        _settingValueMeta,
        settingValue.isAcceptableOrUnknown(
          data['setting_value']!,
          _settingValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingValueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      settingKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_key'],
      )!,
      settingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String settingKey;
  final String settingValue;
  final int updatedAt;
  const AppSettingRow({
    required this.settingKey,
    required this.settingValue,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_key'] = Variable<String>(settingKey);
    map['setting_value'] = Variable<String>(settingValue);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      settingKey: Value(settingKey),
      settingValue: Value(settingValue),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      settingKey: serializer.fromJson<String>(json['settingKey']),
      settingValue: serializer.fromJson<String>(json['settingValue']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingKey': serializer.toJson<String>(settingKey),
      'settingValue': serializer.toJson<String>(settingValue),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith({
    String? settingKey,
    String? settingValue,
    int? updatedAt,
  }) => AppSettingRow(
    settingKey: settingKey ?? this.settingKey,
    settingValue: settingValue ?? this.settingValue,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      settingKey: data.settingKey.present
          ? data.settingKey.value
          : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> settingKey;
  final Value<String> settingValue;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String settingKey,
    required String settingValue,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : settingKey = Value(settingKey),
       settingValue = Value(settingValue),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'setting_key': settingKey,
      if (settingValue != null) 'setting_value': settingValue,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? settingKey,
    Value<String>? settingValue,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (settingValue.present) {
      map['setting_value'] = Variable<String>(settingValue.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KumoDatabase extends GeneratedDatabase {
  _$KumoDatabase(QueryExecutor e) : super(e);
  $KumoDatabaseManager get managers => $KumoDatabaseManager(this);
  late final $MangasTable mangas = $MangasTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $RecentlyReadTable recentlyRead = $RecentlyReadTable(this);
  late final $ReadingProgressEntriesTable readingProgressEntries =
      $ReadingProgressEntriesTable(this);
  late final $ReadChaptersTable readChapters = $ReadChaptersTable(this);
  late final $SourceConfigurationsTable sourceConfigurations =
      $SourceConfigurationsTable(this);
  late final $SourceAssociationsTable sourceAssociations =
      $SourceAssociationsTable(this);
  late final $DownloadTasksTable downloadTasks = $DownloadTasksTable(this);
  late final $DownloadedChaptersTable downloadedChapters =
      $DownloadedChaptersTable(this);
  late final $AnilistMediaListCacheTable anilistMediaListCache =
      $AnilistMediaListCacheTable(this);
  late final $PendingSyncMutationsTable pendingSyncMutations =
      $PendingSyncMutationsTable(this);
  late final $ChapterUpdateStatesTable chapterUpdateStates =
      $ChapterUpdateStatesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    mangas,
    favorites,
    recentlyRead,
    readingProgressEntries,
    readChapters,
    sourceConfigurations,
    sourceAssociations,
    downloadTasks,
    downloadedChapters,
    anilistMediaListCache,
    pendingSyncMutations,
    chapterUpdateStates,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recently_read', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('read_chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('source_associations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'source_configurations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('source_associations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('download_tasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('downloaded_chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('anilist_media_list_cache', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pending_sync_mutations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'mangas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapter_update_state', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MangasTableCreateCompanionBuilder =
    MangasCompanion Function({
      Value<int> anilistMangaId,
      required String titleRomaji,
      Value<String?> titleEnglish,
      Value<String?> titleNative,
      Value<String> synonymsJson,
      Value<String> coverUrl,
      Value<String> bannerUrl,
      Value<String> description,
      Value<String> genresJson,
      Value<int?> averageScore,
      Value<String?> status,
      Value<int?> chaptersCount,
      Value<int?> startYear,
      Value<String?> format,
      Value<String?> countryOfOrigin,
      required int updatedAt,
    });
typedef $$MangasTableUpdateCompanionBuilder =
    MangasCompanion Function({
      Value<int> anilistMangaId,
      Value<String> titleRomaji,
      Value<String?> titleEnglish,
      Value<String?> titleNative,
      Value<String> synonymsJson,
      Value<String> coverUrl,
      Value<String> bannerUrl,
      Value<String> description,
      Value<String> genresJson,
      Value<int?> averageScore,
      Value<String?> status,
      Value<int?> chaptersCount,
      Value<int?> startYear,
      Value<String?> format,
      Value<String?> countryOfOrigin,
      Value<int> updatedAt,
    });

final class $$MangasTableReferences
    extends BaseReferences<_$KumoDatabase, $MangasTable, MangaRow> {
  $$MangasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FavoritesTable, List<FavoriteRow>>
  _favoritesRefsTable(_$KumoDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'mangas__anilist_manga_id__favorites__anilist_manga_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager($_db, $_db.favorites).filter(
      (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
        $_itemColumn<int>('anilist_manga_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecentlyReadTable, List<RecentlyReadRow>>
  _recentlyReadRefsTable(_$KumoDatabase db) => MultiTypedResultKey.fromTable(
    db.recentlyRead,
    aliasName: 'mangas__anilist_manga_id__recently_read__anilist_manga_id',
  );

  $$RecentlyReadTableProcessedTableManager get recentlyReadRefs {
    final manager = $$RecentlyReadTableTableManager($_db, $_db.recentlyRead)
        .filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_recentlyReadRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReadingProgressEntriesTable,
    List<ReadingProgressRow>
  >
  _readingProgressEntriesRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.readingProgressEntries,
        aliasName:
            'mangas__anilist_manga_id__reading_progress__anilist_manga_id',
      );

  $$ReadingProgressEntriesTableProcessedTableManager
  get readingProgressEntriesRefs {
    final manager =
        $$ReadingProgressEntriesTableTableManager(
          $_db,
          $_db.readingProgressEntries,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _readingProgressEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadChaptersTable, List<ReadChapterRow>>
  _readChaptersRefsTable(_$KumoDatabase db) => MultiTypedResultKey.fromTable(
    db.readChapters,
    aliasName: 'mangas__anilist_manga_id__read_chapters__anilist_manga_id',
  );

  $$ReadChaptersTableProcessedTableManager get readChaptersRefs {
    final manager = $$ReadChaptersTableTableManager($_db, $_db.readChapters)
        .filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_readChaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $SourceAssociationsTable,
    List<SourceAssociationRow>
  >
  _sourceAssociationsRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sourceAssociations,
        aliasName:
            'mangas__anilist_manga_id__source_associations__anilist_manga_id',
      );

  $$SourceAssociationsTableProcessedTableManager get sourceAssociationsRefs {
    final manager =
        $$SourceAssociationsTableTableManager(
          $_db,
          $_db.sourceAssociations,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _sourceAssociationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DownloadTasksTable, List<DownloadTaskRow>>
  _downloadTasksRefsTable(_$KumoDatabase db) => MultiTypedResultKey.fromTable(
    db.downloadTasks,
    aliasName: 'mangas__anilist_manga_id__download_tasks__anilist_manga_id',
  );

  $$DownloadTasksTableProcessedTableManager get downloadTasksRefs {
    final manager = $$DownloadTasksTableTableManager($_db, $_db.downloadTasks)
        .filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_downloadTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DownloadedChaptersTable,
    List<DownloadedChapterRow>
  >
  _downloadedChaptersRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.downloadedChapters,
        aliasName:
            'mangas__anilist_manga_id__downloaded_chapters__anilist_manga_id',
      );

  $$DownloadedChaptersTableProcessedTableManager get downloadedChaptersRefs {
    final manager =
        $$DownloadedChaptersTableTableManager(
          $_db,
          $_db.downloadedChapters,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _downloadedChaptersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AnilistMediaListCacheTable,
    List<AnilistMediaListCacheRow>
  >
  _anilistMediaListCacheRefsTable(
    _$KumoDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.anilistMediaListCache,
    aliasName:
        'mangas__anilist_manga_id__anilist_media_list_cache__anilist_manga_id',
  );

  $$AnilistMediaListCacheTableProcessedTableManager
  get anilistMediaListCacheRefs {
    final manager =
        $$AnilistMediaListCacheTableTableManager(
          $_db,
          $_db.anilistMediaListCache,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _anilistMediaListCacheRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PendingSyncMutationsTable,
    List<PendingSyncMutationRow>
  >
  _pendingSyncMutationsRefsTable(
    _$KumoDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pendingSyncMutations,
    aliasName:
        'mangas__anilist_manga_id__pending_sync_mutations__anilist_manga_id',
  );

  $$PendingSyncMutationsTableProcessedTableManager
  get pendingSyncMutationsRefs {
    final manager =
        $$PendingSyncMutationsTableTableManager(
          $_db,
          $_db.pendingSyncMutations,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _pendingSyncMutationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ChapterUpdateStatesTable,
    List<ChapterUpdateStateRow>
  >
  _chapterUpdateStatesRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.chapterUpdateStates,
        aliasName:
            'mangas__anilist_manga_id__chapter_update_state__anilist_manga_id',
      );

  $$ChapterUpdateStatesTableProcessedTableManager get chapterUpdateStatesRefs {
    final manager =
        $$ChapterUpdateStatesTableTableManager(
          $_db,
          $_db.chapterUpdateStates,
        ).filter(
          (f) => f.anilistMangaId.anilistMangaId.sqlEquals(
            $_itemColumn<int>('anilist_manga_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _chapterUpdateStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MangasTableFilterComposer
    extends Composer<_$KumoDatabase, $MangasTable> {
  $$MangasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get anilistMangaId => $composableBuilder(
    column: $table.anilistMangaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEnglish => $composableBuilder(
    column: $table.titleEnglish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synonymsJson => $composableBuilder(
    column: $table.synonymsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averageScore => $composableBuilder(
    column: $table.averageScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chaptersCount => $composableBuilder(
    column: $table.chaptersCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startYear => $composableBuilder(
    column: $table.startYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryOfOrigin => $composableBuilder(
    column: $table.countryOfOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recentlyReadRefs(
    Expression<bool> Function($$RecentlyReadTableFilterComposer f) f,
  ) {
    final $$RecentlyReadTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.recentlyRead,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecentlyReadTableFilterComposer(
            $db: $db,
            $table: $db.recentlyRead,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressEntriesRefs(
    Expression<bool> Function($$ReadingProgressEntriesTableFilterComposer f) f,
  ) {
    final $$ReadingProgressEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.readingProgressEntries,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingProgressEntriesTableFilterComposer(
                $db: $db,
                $table: $db.readingProgressEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> readChaptersRefs(
    Expression<bool> Function($$ReadChaptersTableFilterComposer f) f,
  ) {
    final $$ReadChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.readChapters,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadChaptersTableFilterComposer(
            $db: $db,
            $table: $db.readChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sourceAssociationsRefs(
    Expression<bool> Function($$SourceAssociationsTableFilterComposer f) f,
  ) {
    final $$SourceAssociationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.sourceAssociations,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceAssociationsTableFilterComposer(
            $db: $db,
            $table: $db.sourceAssociations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> downloadTasksRefs(
    Expression<bool> Function($$DownloadTasksTableFilterComposer f) f,
  ) {
    final $$DownloadTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.downloadTasks,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadTasksTableFilterComposer(
            $db: $db,
            $table: $db.downloadTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> downloadedChaptersRefs(
    Expression<bool> Function($$DownloadedChaptersTableFilterComposer f) f,
  ) {
    final $$DownloadedChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.downloadedChapters,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadedChaptersTableFilterComposer(
            $db: $db,
            $table: $db.downloadedChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> anilistMediaListCacheRefs(
    Expression<bool> Function($$AnilistMediaListCacheTableFilterComposer f) f,
  ) {
    final $$AnilistMediaListCacheTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.anilistMediaListCache,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AnilistMediaListCacheTableFilterComposer(
                $db: $db,
                $table: $db.anilistMediaListCache,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> pendingSyncMutationsRefs(
    Expression<bool> Function($$PendingSyncMutationsTableFilterComposer f) f,
  ) {
    final $$PendingSyncMutationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.pendingSyncMutations,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingSyncMutationsTableFilterComposer(
            $db: $db,
            $table: $db.pendingSyncMutations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chapterUpdateStatesRefs(
    Expression<bool> Function($$ChapterUpdateStatesTableFilterComposer f) f,
  ) {
    final $$ChapterUpdateStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.chapterUpdateStates,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChapterUpdateStatesTableFilterComposer(
            $db: $db,
            $table: $db.chapterUpdateStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MangasTableOrderingComposer
    extends Composer<_$KumoDatabase, $MangasTable> {
  $$MangasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get anilistMangaId => $composableBuilder(
    column: $table.anilistMangaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEnglish => $composableBuilder(
    column: $table.titleEnglish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synonymsJson => $composableBuilder(
    column: $table.synonymsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerUrl => $composableBuilder(
    column: $table.bannerUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averageScore => $composableBuilder(
    column: $table.averageScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chaptersCount => $composableBuilder(
    column: $table.chaptersCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startYear => $composableBuilder(
    column: $table.startYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryOfOrigin => $composableBuilder(
    column: $table.countryOfOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MangasTableAnnotationComposer
    extends Composer<_$KumoDatabase, $MangasTable> {
  $$MangasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get anilistMangaId => $composableBuilder(
    column: $table.anilistMangaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleRomaji => $composableBuilder(
    column: $table.titleRomaji,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleEnglish => $composableBuilder(
    column: $table.titleEnglish,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titleNative => $composableBuilder(
    column: $table.titleNative,
    builder: (column) => column,
  );

  GeneratedColumn<String> get synonymsJson => $composableBuilder(
    column: $table.synonymsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get bannerUrl =>
      $composableBuilder(column: $table.bannerUrl, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averageScore => $composableBuilder(
    column: $table.averageScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get chaptersCount => $composableBuilder(
    column: $table.chaptersCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startYear =>
      $composableBuilder(column: $table.startYear, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get countryOfOrigin => $composableBuilder(
    column: $table.countryOfOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recentlyReadRefs<T extends Object>(
    Expression<T> Function($$RecentlyReadTableAnnotationComposer a) f,
  ) {
    final $$RecentlyReadTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.recentlyRead,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecentlyReadTableAnnotationComposer(
            $db: $db,
            $table: $db.recentlyRead,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressEntriesRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressEntriesTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.readingProgressEntries,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReadingProgressEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.readingProgressEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> readChaptersRefs<T extends Object>(
    Expression<T> Function($$ReadChaptersTableAnnotationComposer a) f,
  ) {
    final $$ReadChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.readChapters,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.readChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sourceAssociationsRefs<T extends Object>(
    Expression<T> Function($$SourceAssociationsTableAnnotationComposer a) f,
  ) {
    final $$SourceAssociationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.sourceAssociations,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceAssociationsTableAnnotationComposer(
                $db: $db,
                $table: $db.sourceAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> downloadTasksRefs<T extends Object>(
    Expression<T> Function($$DownloadTasksTableAnnotationComposer a) f,
  ) {
    final $$DownloadTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.downloadTasks,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.downloadTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> downloadedChaptersRefs<T extends Object>(
    Expression<T> Function($$DownloadedChaptersTableAnnotationComposer a) f,
  ) {
    final $$DownloadedChaptersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.downloadedChapters,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DownloadedChaptersTableAnnotationComposer(
                $db: $db,
                $table: $db.downloadedChapters,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> anilistMediaListCacheRefs<T extends Object>(
    Expression<T> Function($$AnilistMediaListCacheTableAnnotationComposer a) f,
  ) {
    final $$AnilistMediaListCacheTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.anilistMediaListCache,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AnilistMediaListCacheTableAnnotationComposer(
                $db: $db,
                $table: $db.anilistMediaListCache,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pendingSyncMutationsRefs<T extends Object>(
    Expression<T> Function($$PendingSyncMutationsTableAnnotationComposer a) f,
  ) {
    final $$PendingSyncMutationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.pendingSyncMutations,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PendingSyncMutationsTableAnnotationComposer(
                $db: $db,
                $table: $db.pendingSyncMutations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> chapterUpdateStatesRefs<T extends Object>(
    Expression<T> Function($$ChapterUpdateStatesTableAnnotationComposer a) f,
  ) {
    final $$ChapterUpdateStatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.anilistMangaId,
          referencedTable: $db.chapterUpdateStates,
          getReferencedColumn: (t) => t.anilistMangaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChapterUpdateStatesTableAnnotationComposer(
                $db: $db,
                $table: $db.chapterUpdateStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MangasTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $MangasTable,
          MangaRow,
          $$MangasTableFilterComposer,
          $$MangasTableOrderingComposer,
          $$MangasTableAnnotationComposer,
          $$MangasTableCreateCompanionBuilder,
          $$MangasTableUpdateCompanionBuilder,
          (MangaRow, $$MangasTableReferences),
          MangaRow,
          PrefetchHooks Function({
            bool favoritesRefs,
            bool recentlyReadRefs,
            bool readingProgressEntriesRefs,
            bool readChaptersRefs,
            bool sourceAssociationsRefs,
            bool downloadTasksRefs,
            bool downloadedChaptersRefs,
            bool anilistMediaListCacheRefs,
            bool pendingSyncMutationsRefs,
            bool chapterUpdateStatesRefs,
          })
        > {
  $$MangasTableTableManager(_$KumoDatabase db, $MangasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MangasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MangasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MangasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> titleRomaji = const Value.absent(),
                Value<String?> titleEnglish = const Value.absent(),
                Value<String?> titleNative = const Value.absent(),
                Value<String> synonymsJson = const Value.absent(),
                Value<String> coverUrl = const Value.absent(),
                Value<String> bannerUrl = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<int?> averageScore = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> chaptersCount = const Value.absent(),
                Value<int?> startYear = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> countryOfOrigin = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => MangasCompanion(
                anilistMangaId: anilistMangaId,
                titleRomaji: titleRomaji,
                titleEnglish: titleEnglish,
                titleNative: titleNative,
                synonymsJson: synonymsJson,
                coverUrl: coverUrl,
                bannerUrl: bannerUrl,
                description: description,
                genresJson: genresJson,
                averageScore: averageScore,
                status: status,
                chaptersCount: chaptersCount,
                startYear: startYear,
                format: format,
                countryOfOrigin: countryOfOrigin,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required String titleRomaji,
                Value<String?> titleEnglish = const Value.absent(),
                Value<String?> titleNative = const Value.absent(),
                Value<String> synonymsJson = const Value.absent(),
                Value<String> coverUrl = const Value.absent(),
                Value<String> bannerUrl = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<int?> averageScore = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> chaptersCount = const Value.absent(),
                Value<int?> startYear = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String?> countryOfOrigin = const Value.absent(),
                required int updatedAt,
              }) => MangasCompanion.insert(
                anilistMangaId: anilistMangaId,
                titleRomaji: titleRomaji,
                titleEnglish: titleEnglish,
                titleNative: titleNative,
                synonymsJson: synonymsJson,
                coverUrl: coverUrl,
                bannerUrl: bannerUrl,
                description: description,
                genresJson: genresJson,
                averageScore: averageScore,
                status: status,
                chaptersCount: chaptersCount,
                startYear: startYear,
                format: format,
                countryOfOrigin: countryOfOrigin,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MangasTable, MangaRow>(table),
                  $$MangasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                favoritesRefs = false,
                recentlyReadRefs = false,
                readingProgressEntriesRefs = false,
                readChaptersRefs = false,
                sourceAssociationsRefs = false,
                downloadTasksRefs = false,
                downloadedChaptersRefs = false,
                anilistMediaListCacheRefs = false,
                pendingSyncMutationsRefs = false,
                chapterUpdateStatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (favoritesRefs) db.favorites,
                    if (recentlyReadRefs) db.recentlyRead,
                    if (readingProgressEntriesRefs) db.readingProgressEntries,
                    if (readChaptersRefs) db.readChapters,
                    if (sourceAssociationsRefs) db.sourceAssociations,
                    if (downloadTasksRefs) db.downloadTasks,
                    if (downloadedChaptersRefs) db.downloadedChapters,
                    if (anilistMediaListCacheRefs) db.anilistMediaListCache,
                    if (pendingSyncMutationsRefs) db.pendingSyncMutations,
                    if (chapterUpdateStatesRefs) db.chapterUpdateStates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          FavoriteRow,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (recentlyReadRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          RecentlyReadRow,
                          $RecentlyReadTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._recentlyReadRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).recentlyReadRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (readingProgressEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          ReadingProgressRow,
                          $ReadingProgressEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._readingProgressEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressEntriesRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (readChaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          ReadChapterRow,
                          $ReadChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._readChaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).readChaptersRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (sourceAssociationsRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          SourceAssociationRow,
                          $SourceAssociationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._sourceAssociationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).sourceAssociationsRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (downloadTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          DownloadTaskRow,
                          $DownloadTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._downloadTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).downloadTasksRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (downloadedChaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          DownloadedChapterRow,
                          $DownloadedChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._downloadedChaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).downloadedChaptersRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (anilistMediaListCacheRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          AnilistMediaListCacheRow,
                          $AnilistMediaListCacheTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._anilistMediaListCacheRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).anilistMediaListCacheRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (pendingSyncMutationsRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          PendingSyncMutationRow,
                          $PendingSyncMutationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._pendingSyncMutationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).pendingSyncMutationsRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                      if (chapterUpdateStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          MangaRow,
                          $MangasTable,
                          ChapterUpdateStateRow,
                          $ChapterUpdateStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MangasTableReferences
                              ._chapterUpdateStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MangasTableReferences(
                                db,
                                table,
                                p0,
                              ).chapterUpdateStatesRefs,
                          currentColumn: 'anilist_manga_id',
                          referencedColumn: 'anilist_manga_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MangasTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $MangasTable,
      MangaRow,
      $$MangasTableFilterComposer,
      $$MangasTableOrderingComposer,
      $$MangasTableAnnotationComposer,
      $$MangasTableCreateCompanionBuilder,
      $$MangasTableUpdateCompanionBuilder,
      (MangaRow, $$MangasTableReferences),
      MangaRow,
      PrefetchHooks Function({
        bool favoritesRefs,
        bool recentlyReadRefs,
        bool readingProgressEntriesRefs,
        bool readChaptersRefs,
        bool sourceAssociationsRefs,
        bool downloadTasksRefs,
        bool downloadedChaptersRefs,
        bool anilistMediaListCacheRefs,
        bool pendingSyncMutationsRefs,
        bool chapterUpdateStatesRefs,
      })
    >;
typedef $$FavoritesTableCreateCompanionBuilder =
    FavoritesCompanion Function({
      Value<int> anilistMangaId,
      required int addedAt,
      Value<bool> notificationsEnabled,
    });
typedef $$FavoritesTableUpdateCompanionBuilder =
    FavoritesCompanion Function({
      Value<int> anilistMangaId,
      Value<int> addedAt,
      Value<bool> notificationsEnabled,
    });

final class $$FavoritesTableReferences
    extends BaseReferences<_$KumoDatabase, $FavoritesTable, FavoriteRow> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) => db.mangas
      .createAlias('favorites__anilist_manga_id__mangas__anilist_manga_id');

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$KumoDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$KumoDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$KumoDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $FavoritesTable,
          FavoriteRow,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (FavoriteRow, $$FavoritesTableReferences),
          FavoriteRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$FavoritesTableTableManager(_$KumoDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => FavoritesCompanion(
                anilistMangaId: anilistMangaId,
                addedAt: addedAt,
                notificationsEnabled: notificationsEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required int addedAt,
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => FavoritesCompanion.insert(
                anilistMangaId: anilistMangaId,
                addedAt: addedAt,
                notificationsEnabled: notificationsEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, FavoriteRow>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable: $$FavoritesTableReferences
                                    ._anilistMangaIdTable(db),
                                referencedColumn: $$FavoritesTableReferences
                                    ._anilistMangaIdTable(db)
                                    .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $FavoritesTable,
      FavoriteRow,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (FavoriteRow, $$FavoritesTableReferences),
      FavoriteRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$RecentlyReadTableCreateCompanionBuilder =
    RecentlyReadCompanion Function({
      Value<int> anilistMangaId,
      required int lastOpenedAt,
    });
typedef $$RecentlyReadTableUpdateCompanionBuilder =
    RecentlyReadCompanion Function({
      Value<int> anilistMangaId,
      Value<int> lastOpenedAt,
    });

final class $$RecentlyReadTableReferences
    extends
        BaseReferences<_$KumoDatabase, $RecentlyReadTable, RecentlyReadRow> {
  $$RecentlyReadTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) => db.mangas
      .createAlias('recently_read__anilist_manga_id__mangas__anilist_manga_id');

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecentlyReadTableFilterComposer
    extends Composer<_$KumoDatabase, $RecentlyReadTable> {
  $$RecentlyReadTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecentlyReadTableOrderingComposer
    extends Composer<_$KumoDatabase, $RecentlyReadTable> {
  $$RecentlyReadTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecentlyReadTableAnnotationComposer
    extends Composer<_$KumoDatabase, $RecentlyReadTable> {
  $$RecentlyReadTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecentlyReadTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $RecentlyReadTable,
          RecentlyReadRow,
          $$RecentlyReadTableFilterComposer,
          $$RecentlyReadTableOrderingComposer,
          $$RecentlyReadTableAnnotationComposer,
          $$RecentlyReadTableCreateCompanionBuilder,
          $$RecentlyReadTableUpdateCompanionBuilder,
          (RecentlyReadRow, $$RecentlyReadTableReferences),
          RecentlyReadRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$RecentlyReadTableTableManager(_$KumoDatabase db, $RecentlyReadTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentlyReadTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentlyReadTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentlyReadTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<int> lastOpenedAt = const Value.absent(),
              }) => RecentlyReadCompanion(
                anilistMangaId: anilistMangaId,
                lastOpenedAt: lastOpenedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required int lastOpenedAt,
              }) => RecentlyReadCompanion.insert(
                anilistMangaId: anilistMangaId,
                lastOpenedAt: lastOpenedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentlyReadTable, RecentlyReadRow>(table),
                  $$RecentlyReadTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable: $$RecentlyReadTableReferences
                                    ._anilistMangaIdTable(db),
                                referencedColumn: $$RecentlyReadTableReferences
                                    ._anilistMangaIdTable(db)
                                    .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecentlyReadTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $RecentlyReadTable,
      RecentlyReadRow,
      $$RecentlyReadTableFilterComposer,
      $$RecentlyReadTableOrderingComposer,
      $$RecentlyReadTableAnnotationComposer,
      $$RecentlyReadTableCreateCompanionBuilder,
      $$RecentlyReadTableUpdateCompanionBuilder,
      (RecentlyReadRow, $$RecentlyReadTableReferences),
      RecentlyReadRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$ReadingProgressEntriesTableCreateCompanionBuilder =
    ReadingProgressEntriesCompanion Function({
      Value<int> anilistMangaId,
      required String chapterId,
      Value<int> pageIndex,
      Value<double> pageOffsetFraction,
      Value<double> chapterProgress,
      Value<bool> completed,
      required int updatedAt,
    });
typedef $$ReadingProgressEntriesTableUpdateCompanionBuilder =
    ReadingProgressEntriesCompanion Function({
      Value<int> anilistMangaId,
      Value<String> chapterId,
      Value<int> pageIndex,
      Value<double> pageOffsetFraction,
      Value<double> chapterProgress,
      Value<bool> completed,
      Value<int> updatedAt,
    });

final class $$ReadingProgressEntriesTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $ReadingProgressEntriesTable,
          ReadingProgressRow
        > {
  $$ReadingProgressEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'reading_progress__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressEntriesTableFilterComposer
    extends Composer<_$KumoDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pageOffsetFraction => $composableBuilder(
    column: $table.pageOffsetFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chapterProgress => $composableBuilder(
    column: $table.chapterProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressEntriesTableOrderingComposer
    extends Composer<_$KumoDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pageOffsetFraction => $composableBuilder(
    column: $table.pageOffsetFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chapterProgress => $composableBuilder(
    column: $table.chapterProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressEntriesTableAnnotationComposer
    extends Composer<_$KumoDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<double> get pageOffsetFraction => $composableBuilder(
    column: $table.pageOffsetFraction,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chapterProgress => $composableBuilder(
    column: $table.chapterProgress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $ReadingProgressEntriesTable,
          ReadingProgressRow,
          $$ReadingProgressEntriesTableFilterComposer,
          $$ReadingProgressEntriesTableOrderingComposer,
          $$ReadingProgressEntriesTableAnnotationComposer,
          $$ReadingProgressEntriesTableCreateCompanionBuilder,
          $$ReadingProgressEntriesTableUpdateCompanionBuilder,
          (ReadingProgressRow, $$ReadingProgressEntriesTableReferences),
          ReadingProgressRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$ReadingProgressEntriesTableTableManager(
    _$KumoDatabase db,
    $ReadingProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReadingProgressEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReadingProgressEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<double> pageOffsetFraction = const Value.absent(),
                Value<double> chapterProgress = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ReadingProgressEntriesCompanion(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                pageIndex: pageIndex,
                pageOffsetFraction: pageOffsetFraction,
                chapterProgress: chapterProgress,
                completed: completed,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required String chapterId,
                Value<int> pageIndex = const Value.absent(),
                Value<double> pageOffsetFraction = const Value.absent(),
                Value<double> chapterProgress = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                required int updatedAt,
              }) => ReadingProgressEntriesCompanion.insert(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                pageIndex: pageIndex,
                pageOffsetFraction: pageOffsetFraction,
                chapterProgress: chapterProgress,
                completed: completed,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingProgressEntriesTable, ReadingProgressRow>(
                    table,
                  ),
                  $$ReadingProgressEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$ReadingProgressEntriesTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$ReadingProgressEntriesTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadingProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $ReadingProgressEntriesTable,
      ReadingProgressRow,
      $$ReadingProgressEntriesTableFilterComposer,
      $$ReadingProgressEntriesTableOrderingComposer,
      $$ReadingProgressEntriesTableAnnotationComposer,
      $$ReadingProgressEntriesTableCreateCompanionBuilder,
      $$ReadingProgressEntriesTableUpdateCompanionBuilder,
      (ReadingProgressRow, $$ReadingProgressEntriesTableReferences),
      ReadingProgressRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$ReadChaptersTableCreateCompanionBuilder =
    ReadChaptersCompanion Function({
      required int anilistMangaId,
      required String chapterId,
      Value<int?> legacySourceIndex,
      required int readAt,
      Value<int> rowid,
    });
typedef $$ReadChaptersTableUpdateCompanionBuilder =
    ReadChaptersCompanion Function({
      Value<int> anilistMangaId,
      Value<String> chapterId,
      Value<int?> legacySourceIndex,
      Value<int> readAt,
      Value<int> rowid,
    });

final class $$ReadChaptersTableReferences
    extends BaseReferences<_$KumoDatabase, $ReadChaptersTable, ReadChapterRow> {
  $$ReadChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) => db.mangas
      .createAlias('read_chapters__anilist_manga_id__mangas__anilist_manga_id');

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadChaptersTableFilterComposer
    extends Composer<_$KumoDatabase, $ReadChaptersTable> {
  $$ReadChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legacySourceIndex => $composableBuilder(
    column: $table.legacySourceIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadChaptersTableOrderingComposer
    extends Composer<_$KumoDatabase, $ReadChaptersTable> {
  $$ReadChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legacySourceIndex => $composableBuilder(
    column: $table.legacySourceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadChaptersTableAnnotationComposer
    extends Composer<_$KumoDatabase, $ReadChaptersTable> {
  $$ReadChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get legacySourceIndex => $composableBuilder(
    column: $table.legacySourceIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadChaptersTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $ReadChaptersTable,
          ReadChapterRow,
          $$ReadChaptersTableFilterComposer,
          $$ReadChaptersTableOrderingComposer,
          $$ReadChaptersTableAnnotationComposer,
          $$ReadChaptersTableCreateCompanionBuilder,
          $$ReadChaptersTableUpdateCompanionBuilder,
          (ReadChapterRow, $$ReadChaptersTableReferences),
          ReadChapterRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$ReadChaptersTableTableManager(_$KumoDatabase db, $ReadChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<int?> legacySourceIndex = const Value.absent(),
                Value<int> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadChaptersCompanion(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                legacySourceIndex: legacySourceIndex,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int anilistMangaId,
                required String chapterId,
                Value<int?> legacySourceIndex = const Value.absent(),
                required int readAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadChaptersCompanion.insert(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                legacySourceIndex: legacySourceIndex,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadChaptersTable, ReadChapterRow>(table),
                  $$ReadChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable: $$ReadChaptersTableReferences
                                    ._anilistMangaIdTable(db),
                                referencedColumn: $$ReadChaptersTableReferences
                                    ._anilistMangaIdTable(db)
                                    .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReadChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $ReadChaptersTable,
      ReadChapterRow,
      $$ReadChaptersTableFilterComposer,
      $$ReadChaptersTableOrderingComposer,
      $$ReadChaptersTableAnnotationComposer,
      $$ReadChaptersTableCreateCompanionBuilder,
      $$ReadChaptersTableUpdateCompanionBuilder,
      (ReadChapterRow, $$ReadChaptersTableReferences),
      ReadChapterRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$SourceConfigurationsTableCreateCompanionBuilder =
    SourceConfigurationsCompanion Function({
      required String sourceId,
      required String baseUrl,
      Value<String> preferredLanguage,
      Value<bool> isEnabled,
      Value<int> priorityOrder,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$SourceConfigurationsTableUpdateCompanionBuilder =
    SourceConfigurationsCompanion Function({
      Value<String> sourceId,
      Value<String> baseUrl,
      Value<String> preferredLanguage,
      Value<bool> isEnabled,
      Value<int> priorityOrder,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$SourceConfigurationsTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $SourceConfigurationsTable,
          SourceConfigurationRow
        > {
  $$SourceConfigurationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $SourceAssociationsTable,
    List<SourceAssociationRow>
  >
  _sourceAssociationsRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sourceAssociations,
        aliasName:
            'source_configurations__source_id__source_associations__source_id',
      );

  $$SourceAssociationsTableProcessedTableManager get sourceAssociationsRefs {
    final manager =
        $$SourceAssociationsTableTableManager(
          $_db,
          $_db.sourceAssociations,
        ).filter(
          (f) =>
              f.sourceId.sourceId.sqlEquals($_itemColumn<String>('source_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _sourceAssociationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DownloadTasksTable, List<DownloadTaskRow>>
  _downloadTasksRefsTable(_$KumoDatabase db) => MultiTypedResultKey.fromTable(
    db.downloadTasks,
    aliasName: 'source_configurations__source_id__download_tasks__source_id',
  );

  $$DownloadTasksTableProcessedTableManager get downloadTasksRefs {
    final manager = $$DownloadTasksTableTableManager($_db, $_db.downloadTasks)
        .filter(
          (f) =>
              f.sourceId.sourceId.sqlEquals($_itemColumn<String>('source_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_downloadTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DownloadedChaptersTable,
    List<DownloadedChapterRow>
  >
  _downloadedChaptersRefsTable(_$KumoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.downloadedChapters,
        aliasName:
            'source_configurations__source_id__downloaded_chapters__source_id',
      );

  $$DownloadedChaptersTableProcessedTableManager get downloadedChaptersRefs {
    final manager =
        $$DownloadedChaptersTableTableManager(
          $_db,
          $_db.downloadedChapters,
        ).filter(
          (f) =>
              f.sourceId.sourceId.sqlEquals($_itemColumn<String>('source_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _downloadedChaptersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourceConfigurationsTableFilterComposer
    extends Composer<_$KumoDatabase, $SourceConfigurationsTable> {
  $$SourceConfigurationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredLanguage => $composableBuilder(
    column: $table.preferredLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sourceAssociationsRefs(
    Expression<bool> Function($$SourceAssociationsTableFilterComposer f) f,
  ) {
    final $$SourceAssociationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sourceAssociations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceAssociationsTableFilterComposer(
            $db: $db,
            $table: $db.sourceAssociations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> downloadTasksRefs(
    Expression<bool> Function($$DownloadTasksTableFilterComposer f) f,
  ) {
    final $$DownloadTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.downloadTasks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadTasksTableFilterComposer(
            $db: $db,
            $table: $db.downloadTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> downloadedChaptersRefs(
    Expression<bool> Function($$DownloadedChaptersTableFilterComposer f) f,
  ) {
    final $$DownloadedChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.downloadedChapters,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadedChaptersTableFilterComposer(
            $db: $db,
            $table: $db.downloadedChapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourceConfigurationsTableOrderingComposer
    extends Composer<_$KumoDatabase, $SourceConfigurationsTable> {
  $$SourceConfigurationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredLanguage => $composableBuilder(
    column: $table.preferredLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourceConfigurationsTableAnnotationComposer
    extends Composer<_$KumoDatabase, $SourceConfigurationsTable> {
  $$SourceConfigurationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get preferredLanguage => $composableBuilder(
    column: $table.preferredLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> sourceAssociationsRefs<T extends Object>(
    Expression<T> Function($$SourceAssociationsTableAnnotationComposer a) f,
  ) {
    final $$SourceAssociationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceAssociations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceAssociationsTableAnnotationComposer(
                $db: $db,
                $table: $db.sourceAssociations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> downloadTasksRefs<T extends Object>(
    Expression<T> Function($$DownloadTasksTableAnnotationComposer a) f,
  ) {
    final $$DownloadTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.downloadTasks,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DownloadTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.downloadTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> downloadedChaptersRefs<T extends Object>(
    Expression<T> Function($$DownloadedChaptersTableAnnotationComposer a) f,
  ) {
    final $$DownloadedChaptersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.downloadedChapters,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DownloadedChaptersTableAnnotationComposer(
                $db: $db,
                $table: $db.downloadedChapters,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SourceConfigurationsTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $SourceConfigurationsTable,
          SourceConfigurationRow,
          $$SourceConfigurationsTableFilterComposer,
          $$SourceConfigurationsTableOrderingComposer,
          $$SourceConfigurationsTableAnnotationComposer,
          $$SourceConfigurationsTableCreateCompanionBuilder,
          $$SourceConfigurationsTableUpdateCompanionBuilder,
          (SourceConfigurationRow, $$SourceConfigurationsTableReferences),
          SourceConfigurationRow,
          PrefetchHooks Function({
            bool sourceAssociationsRefs,
            bool downloadTasksRefs,
            bool downloadedChaptersRefs,
          })
        > {
  $$SourceConfigurationsTableTableManager(
    _$KumoDatabase db,
    $SourceConfigurationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourceConfigurationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourceConfigurationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SourceConfigurationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> preferredLanguage = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> priorityOrder = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceConfigurationsCompanion(
                sourceId: sourceId,
                baseUrl: baseUrl,
                preferredLanguage: preferredLanguage,
                isEnabled: isEnabled,
                priorityOrder: priorityOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String baseUrl,
                Value<String> preferredLanguage = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> priorityOrder = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SourceConfigurationsCompanion.insert(
                sourceId: sourceId,
                baseUrl: baseUrl,
                preferredLanguage: preferredLanguage,
                isEnabled: isEnabled,
                priorityOrder: priorityOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SourceConfigurationsTable,
                    SourceConfigurationRow
                  >(table),
                  $$SourceConfigurationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sourceAssociationsRefs = false,
                downloadTasksRefs = false,
                downloadedChaptersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sourceAssociationsRefs) db.sourceAssociations,
                    if (downloadTasksRefs) db.downloadTasks,
                    if (downloadedChaptersRefs) db.downloadedChapters,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sourceAssociationsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceConfigurationRow,
                          $SourceConfigurationsTable,
                          SourceAssociationRow,
                          $SourceAssociationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceConfigurationsTableReferences
                              ._sourceAssociationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceConfigurationsTableReferences(
                                db,
                                table,
                                p0,
                              ).sourceAssociationsRefs,
                          currentColumn: 'source_id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (downloadTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceConfigurationRow,
                          $SourceConfigurationsTable,
                          DownloadTaskRow,
                          $DownloadTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceConfigurationsTableReferences
                              ._downloadTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceConfigurationsTableReferences(
                                db,
                                table,
                                p0,
                              ).downloadTasksRefs,
                          currentColumn: 'source_id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (downloadedChaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceConfigurationRow,
                          $SourceConfigurationsTable,
                          DownloadedChapterRow,
                          $DownloadedChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceConfigurationsTableReferences
                              ._downloadedChaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceConfigurationsTableReferences(
                                db,
                                table,
                                p0,
                              ).downloadedChaptersRefs,
                          currentColumn: 'source_id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourceConfigurationsTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $SourceConfigurationsTable,
      SourceConfigurationRow,
      $$SourceConfigurationsTableFilterComposer,
      $$SourceConfigurationsTableOrderingComposer,
      $$SourceConfigurationsTableAnnotationComposer,
      $$SourceConfigurationsTableCreateCompanionBuilder,
      $$SourceConfigurationsTableUpdateCompanionBuilder,
      (SourceConfigurationRow, $$SourceConfigurationsTableReferences),
      SourceConfigurationRow,
      PrefetchHooks Function({
        bool sourceAssociationsRefs,
        bool downloadTasksRefs,
        bool downloadedChaptersRefs,
      })
    >;
typedef $$SourceAssociationsTableCreateCompanionBuilder =
    SourceAssociationsCompanion Function({
      required int anilistMangaId,
      required String sourceId,
      required String sourceTitle,
      Value<String?> cataloguePath,
      Value<String?> readerPath,
      Value<String> language,
      Value<bool> isUserConfirmed,
      Value<double> matchScore,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$SourceAssociationsTableUpdateCompanionBuilder =
    SourceAssociationsCompanion Function({
      Value<int> anilistMangaId,
      Value<String> sourceId,
      Value<String> sourceTitle,
      Value<String?> cataloguePath,
      Value<String?> readerPath,
      Value<String> language,
      Value<bool> isUserConfirmed,
      Value<double> matchScore,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$SourceAssociationsTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $SourceAssociationsTable,
          SourceAssociationRow
        > {
  $$SourceAssociationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'source_associations__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceConfigurationsTable _sourceIdTable(_$KumoDatabase db) =>
      db.sourceConfigurations.createAlias(
        'source_associations__source_id__source_configurations__source_id',
      );

  $$SourceConfigurationsTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourceConfigurationsTableTableManager(
      $_db,
      $_db.sourceConfigurations,
    ).filter((f) => f.sourceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SourceAssociationsTableFilterComposer
    extends Composer<_$KumoDatabase, $SourceAssociationsTable> {
  $$SourceAssociationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cataloguePath => $composableBuilder(
    column: $table.cataloguePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readerPath => $composableBuilder(
    column: $table.readerPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUserConfirmed => $composableBuilder(
    column: $table.isUserConfirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableFilterComposer get sourceId {
    final $$SourceConfigurationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sourceConfigurations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceConfigurationsTableFilterComposer(
            $db: $db,
            $table: $db.sourceConfigurations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SourceAssociationsTableOrderingComposer
    extends Composer<_$KumoDatabase, $SourceAssociationsTable> {
  $$SourceAssociationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cataloguePath => $composableBuilder(
    column: $table.cataloguePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readerPath => $composableBuilder(
    column: $table.readerPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUserConfirmed => $composableBuilder(
    column: $table.isUserConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableOrderingComposer get sourceId {
    final $$SourceConfigurationsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableOrderingComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$SourceAssociationsTableAnnotationComposer
    extends Composer<_$KumoDatabase, $SourceAssociationsTable> {
  $$SourceAssociationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceTitle => $composableBuilder(
    column: $table.sourceTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cataloguePath => $composableBuilder(
    column: $table.cataloguePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readerPath => $composableBuilder(
    column: $table.readerPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<bool> get isUserConfirmed => $composableBuilder(
    column: $table.isUserConfirmed,
    builder: (column) => column,
  );

  GeneratedColumn<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableAnnotationComposer get sourceId {
    final $$SourceConfigurationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableAnnotationComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$SourceAssociationsTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $SourceAssociationsTable,
          SourceAssociationRow,
          $$SourceAssociationsTableFilterComposer,
          $$SourceAssociationsTableOrderingComposer,
          $$SourceAssociationsTableAnnotationComposer,
          $$SourceAssociationsTableCreateCompanionBuilder,
          $$SourceAssociationsTableUpdateCompanionBuilder,
          (SourceAssociationRow, $$SourceAssociationsTableReferences),
          SourceAssociationRow,
          PrefetchHooks Function({bool anilistMangaId, bool sourceId})
        > {
  $$SourceAssociationsTableTableManager(
    _$KumoDatabase db,
    $SourceAssociationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourceAssociationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourceAssociationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourceAssociationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceTitle = const Value.absent(),
                Value<String?> cataloguePath = const Value.absent(),
                Value<String?> readerPath = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> isUserConfirmed = const Value.absent(),
                Value<double> matchScore = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceAssociationsCompanion(
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                sourceTitle: sourceTitle,
                cataloguePath: cataloguePath,
                readerPath: readerPath,
                language: language,
                isUserConfirmed: isUserConfirmed,
                matchScore: matchScore,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int anilistMangaId,
                required String sourceId,
                required String sourceTitle,
                Value<String?> cataloguePath = const Value.absent(),
                Value<String?> readerPath = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<bool> isUserConfirmed = const Value.absent(),
                Value<double> matchScore = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SourceAssociationsCompanion.insert(
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                sourceTitle: sourceTitle,
                cataloguePath: cataloguePath,
                readerPath: readerPath,
                language: language,
                isUserConfirmed: isUserConfirmed,
                matchScore: matchScore,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourceAssociationsTable, SourceAssociationRow>(
                    table,
                  ),
                  $$SourceAssociationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false, sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$SourceAssociationsTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$SourceAssociationsTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }
                    if (sourceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sourceId,
                                referencedTable:
                                    $$SourceAssociationsTableReferences
                                        ._sourceIdTable(db),
                                referencedColumn:
                                    $$SourceAssociationsTableReferences
                                        ._sourceIdTable(db)
                                        .sourceId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SourceAssociationsTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $SourceAssociationsTable,
      SourceAssociationRow,
      $$SourceAssociationsTableFilterComposer,
      $$SourceAssociationsTableOrderingComposer,
      $$SourceAssociationsTableAnnotationComposer,
      $$SourceAssociationsTableCreateCompanionBuilder,
      $$SourceAssociationsTableUpdateCompanionBuilder,
      (SourceAssociationRow, $$SourceAssociationsTableReferences),
      SourceAssociationRow,
      PrefetchHooks Function({bool anilistMangaId, bool sourceId})
    >;
typedef $$DownloadTasksTableCreateCompanionBuilder =
    DownloadTasksCompanion Function({
      required String taskId,
      required int anilistMangaId,
      required String sourceId,
      required String chapterId,
      required String chapterTitle,
      Value<int> sourceIndex,
      required String chapterPayloadJson,
      required String status,
      Value<double> progress,
      Value<int> downloadedPages,
      Value<int> totalPages,
      Value<String?> errorCode,
      Value<String?> errorMessage,
      Value<bool> isProtected,
      required int queuedAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$DownloadTasksTableUpdateCompanionBuilder =
    DownloadTasksCompanion Function({
      Value<String> taskId,
      Value<int> anilistMangaId,
      Value<String> sourceId,
      Value<String> chapterId,
      Value<String> chapterTitle,
      Value<int> sourceIndex,
      Value<String> chapterPayloadJson,
      Value<String> status,
      Value<double> progress,
      Value<int> downloadedPages,
      Value<int> totalPages,
      Value<String?> errorCode,
      Value<String?> errorMessage,
      Value<bool> isProtected,
      Value<int> queuedAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$DownloadTasksTableReferences
    extends
        BaseReferences<_$KumoDatabase, $DownloadTasksTable, DownloadTaskRow> {
  $$DownloadTasksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'download_tasks__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceConfigurationsTable _sourceIdTable(_$KumoDatabase db) =>
      db.sourceConfigurations.createAlias(
        'download_tasks__source_id__source_configurations__source_id',
      );

  $$SourceConfigurationsTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourceConfigurationsTableTableManager(
      $_db,
      $_db.sourceConfigurations,
    ).filter((f) => f.sourceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DownloadTasksTableFilterComposer
    extends Composer<_$KumoDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterPayloadJson => $composableBuilder(
    column: $table.chapterPayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedPages => $composableBuilder(
    column: $table.downloadedPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableFilterComposer get sourceId {
    final $$SourceConfigurationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sourceConfigurations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceConfigurationsTableFilterComposer(
            $db: $db,
            $table: $db.sourceConfigurations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DownloadTasksTableOrderingComposer
    extends Composer<_$KumoDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterPayloadJson => $composableBuilder(
    column: $table.chapterPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedPages => $composableBuilder(
    column: $table.downloadedPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableOrderingComposer get sourceId {
    final $$SourceConfigurationsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableOrderingComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DownloadTasksTableAnnotationComposer
    extends Composer<_$KumoDatabase, $DownloadTasksTable> {
  $$DownloadTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterPayloadJson => $composableBuilder(
    column: $table.chapterPayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get downloadedPages => $composableBuilder(
    column: $table.downloadedPages,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => column,
  );

  GeneratedColumn<int> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableAnnotationComposer get sourceId {
    final $$SourceConfigurationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableAnnotationComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DownloadTasksTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $DownloadTasksTable,
          DownloadTaskRow,
          $$DownloadTasksTableFilterComposer,
          $$DownloadTasksTableOrderingComposer,
          $$DownloadTasksTableAnnotationComposer,
          $$DownloadTasksTableCreateCompanionBuilder,
          $$DownloadTasksTableUpdateCompanionBuilder,
          (DownloadTaskRow, $$DownloadTasksTableReferences),
          DownloadTaskRow,
          PrefetchHooks Function({bool anilistMangaId, bool sourceId})
        > {
  $$DownloadTasksTableTableManager(_$KumoDatabase db, $DownloadTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> taskId = const Value.absent(),
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> sourceIndex = const Value.absent(),
                Value<String> chapterPayloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> downloadedPages = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<int> queuedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion(
                taskId: taskId,
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                chapterId: chapterId,
                chapterTitle: chapterTitle,
                sourceIndex: sourceIndex,
                chapterPayloadJson: chapterPayloadJson,
                status: status,
                progress: progress,
                downloadedPages: downloadedPages,
                totalPages: totalPages,
                errorCode: errorCode,
                errorMessage: errorMessage,
                isProtected: isProtected,
                queuedAt: queuedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String taskId,
                required int anilistMangaId,
                required String sourceId,
                required String chapterId,
                required String chapterTitle,
                Value<int> sourceIndex = const Value.absent(),
                required String chapterPayloadJson,
                required String status,
                Value<double> progress = const Value.absent(),
                Value<int> downloadedPages = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                required int queuedAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DownloadTasksCompanion.insert(
                taskId: taskId,
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                chapterId: chapterId,
                chapterTitle: chapterTitle,
                sourceIndex: sourceIndex,
                chapterPayloadJson: chapterPayloadJson,
                status: status,
                progress: progress,
                downloadedPages: downloadedPages,
                totalPages: totalPages,
                errorCode: errorCode,
                errorMessage: errorMessage,
                isProtected: isProtected,
                queuedAt: queuedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadTasksTable, DownloadTaskRow>(table),
                  $$DownloadTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false, sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable: $$DownloadTasksTableReferences
                                    ._anilistMangaIdTable(db),
                                referencedColumn: $$DownloadTasksTableReferences
                                    ._anilistMangaIdTable(db)
                                    .anilistMangaId,
                              )
                              as T;
                    }
                    if (sourceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sourceId,
                                referencedTable: $$DownloadTasksTableReferences
                                    ._sourceIdTable(db),
                                referencedColumn: $$DownloadTasksTableReferences
                                    ._sourceIdTable(db)
                                    .sourceId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DownloadTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $DownloadTasksTable,
      DownloadTaskRow,
      $$DownloadTasksTableFilterComposer,
      $$DownloadTasksTableOrderingComposer,
      $$DownloadTasksTableAnnotationComposer,
      $$DownloadTasksTableCreateCompanionBuilder,
      $$DownloadTasksTableUpdateCompanionBuilder,
      (DownloadTaskRow, $$DownloadTasksTableReferences),
      DownloadTaskRow,
      PrefetchHooks Function({bool anilistMangaId, bool sourceId})
    >;
typedef $$DownloadedChaptersTableCreateCompanionBuilder =
    DownloadedChaptersCompanion Function({
      required int anilistMangaId,
      required String chapterId,
      required String sourceId,
      required String chapterTitle,
      Value<int> sourceIndex,
      required String pageUrlsJson,
      Value<String> headersJson,
      required int expectedPages,
      required int presentPages,
      Value<int> totalSizeBytes,
      required String manifestStatus,
      Value<bool> isProtected,
      required int downloadedAt,
      required int lastAccessedAt,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$DownloadedChaptersTableUpdateCompanionBuilder =
    DownloadedChaptersCompanion Function({
      Value<int> anilistMangaId,
      Value<String> chapterId,
      Value<String> sourceId,
      Value<String> chapterTitle,
      Value<int> sourceIndex,
      Value<String> pageUrlsJson,
      Value<String> headersJson,
      Value<int> expectedPages,
      Value<int> presentPages,
      Value<int> totalSizeBytes,
      Value<String> manifestStatus,
      Value<bool> isProtected,
      Value<int> downloadedAt,
      Value<int> lastAccessedAt,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

final class $$DownloadedChaptersTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $DownloadedChaptersTable,
          DownloadedChapterRow
        > {
  $$DownloadedChaptersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'downloaded_chapters__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceConfigurationsTable _sourceIdTable(_$KumoDatabase db) =>
      db.sourceConfigurations.createAlias(
        'downloaded_chapters__source_id__source_configurations__source_id',
      );

  $$SourceConfigurationsTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourceConfigurationsTableTableManager(
      $_db,
      $_db.sourceConfigurations,
    ).filter((f) => f.sourceId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DownloadedChaptersTableFilterComposer
    extends Composer<_$KumoDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageUrlsJson => $composableBuilder(
    column: $table.pageUrlsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedPages => $composableBuilder(
    column: $table.expectedPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get presentPages => $composableBuilder(
    column: $table.presentPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSizeBytes => $composableBuilder(
    column: $table.totalSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestStatus => $composableBuilder(
    column: $table.manifestStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableFilterComposer get sourceId {
    final $$SourceConfigurationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sourceConfigurations,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceConfigurationsTableFilterComposer(
            $db: $db,
            $table: $db.sourceConfigurations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DownloadedChaptersTableOrderingComposer
    extends Composer<_$KumoDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageUrlsJson => $composableBuilder(
    column: $table.pageUrlsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedPages => $composableBuilder(
    column: $table.expectedPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get presentPages => $composableBuilder(
    column: $table.presentPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSizeBytes => $composableBuilder(
    column: $table.totalSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestStatus => $composableBuilder(
    column: $table.manifestStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableOrderingComposer get sourceId {
    final $$SourceConfigurationsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableOrderingComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DownloadedChaptersTableAnnotationComposer
    extends Composer<_$KumoDatabase, $DownloadedChaptersTable> {
  $$DownloadedChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceIndex => $composableBuilder(
    column: $table.sourceIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pageUrlsJson => $composableBuilder(
    column: $table.pageUrlsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedPages => $composableBuilder(
    column: $table.expectedPages,
    builder: (column) => column,
  );

  GeneratedColumn<int> get presentPages => $composableBuilder(
    column: $table.presentPages,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSizeBytes => $composableBuilder(
    column: $table.totalSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manifestStatus => $composableBuilder(
    column: $table.manifestStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => column,
  );

  GeneratedColumn<int> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceConfigurationsTableAnnotationComposer get sourceId {
    final $$SourceConfigurationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.sourceConfigurations,
          getReferencedColumn: (t) => t.sourceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SourceConfigurationsTableAnnotationComposer(
                $db: $db,
                $table: $db.sourceConfigurations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DownloadedChaptersTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $DownloadedChaptersTable,
          DownloadedChapterRow,
          $$DownloadedChaptersTableFilterComposer,
          $$DownloadedChaptersTableOrderingComposer,
          $$DownloadedChaptersTableAnnotationComposer,
          $$DownloadedChaptersTableCreateCompanionBuilder,
          $$DownloadedChaptersTableUpdateCompanionBuilder,
          (DownloadedChapterRow, $$DownloadedChaptersTableReferences),
          DownloadedChapterRow,
          PrefetchHooks Function({bool anilistMangaId, bool sourceId})
        > {
  $$DownloadedChaptersTableTableManager(
    _$KumoDatabase db,
    $DownloadedChaptersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadedChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadedChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadedChaptersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<int> sourceIndex = const Value.absent(),
                Value<String> pageUrlsJson = const Value.absent(),
                Value<String> headersJson = const Value.absent(),
                Value<int> expectedPages = const Value.absent(),
                Value<int> presentPages = const Value.absent(),
                Value<int> totalSizeBytes = const Value.absent(),
                Value<String> manifestStatus = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<int> downloadedAt = const Value.absent(),
                Value<int> lastAccessedAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadedChaptersCompanion(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                sourceId: sourceId,
                chapterTitle: chapterTitle,
                sourceIndex: sourceIndex,
                pageUrlsJson: pageUrlsJson,
                headersJson: headersJson,
                expectedPages: expectedPages,
                presentPages: presentPages,
                totalSizeBytes: totalSizeBytes,
                manifestStatus: manifestStatus,
                isProtected: isProtected,
                downloadedAt: downloadedAt,
                lastAccessedAt: lastAccessedAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int anilistMangaId,
                required String chapterId,
                required String sourceId,
                required String chapterTitle,
                Value<int> sourceIndex = const Value.absent(),
                required String pageUrlsJson,
                Value<String> headersJson = const Value.absent(),
                required int expectedPages,
                required int presentPages,
                Value<int> totalSizeBytes = const Value.absent(),
                required String manifestStatus,
                Value<bool> isProtected = const Value.absent(),
                required int downloadedAt,
                required int lastAccessedAt,
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadedChaptersCompanion.insert(
                anilistMangaId: anilistMangaId,
                chapterId: chapterId,
                sourceId: sourceId,
                chapterTitle: chapterTitle,
                sourceIndex: sourceIndex,
                pageUrlsJson: pageUrlsJson,
                headersJson: headersJson,
                expectedPages: expectedPages,
                presentPages: presentPages,
                totalSizeBytes: totalSizeBytes,
                manifestStatus: manifestStatus,
                isProtected: isProtected,
                downloadedAt: downloadedAt,
                lastAccessedAt: lastAccessedAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadedChaptersTable, DownloadedChapterRow>(
                    table,
                  ),
                  $$DownloadedChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false, sourceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$DownloadedChaptersTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$DownloadedChaptersTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }
                    if (sourceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sourceId,
                                referencedTable:
                                    $$DownloadedChaptersTableReferences
                                        ._sourceIdTable(db),
                                referencedColumn:
                                    $$DownloadedChaptersTableReferences
                                        ._sourceIdTable(db)
                                        .sourceId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DownloadedChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $DownloadedChaptersTable,
      DownloadedChapterRow,
      $$DownloadedChaptersTableFilterComposer,
      $$DownloadedChaptersTableOrderingComposer,
      $$DownloadedChaptersTableAnnotationComposer,
      $$DownloadedChaptersTableCreateCompanionBuilder,
      $$DownloadedChaptersTableUpdateCompanionBuilder,
      (DownloadedChapterRow, $$DownloadedChaptersTableReferences),
      DownloadedChapterRow,
      PrefetchHooks Function({bool anilistMangaId, bool sourceId})
    >;
typedef $$AnilistMediaListCacheTableCreateCompanionBuilder =
    AnilistMediaListCacheCompanion Function({
      Value<int> anilistMangaId,
      required int anilistUserId,
      required int entryId,
      required String status,
      Value<int> progress,
      Value<int> repeatCount,
      Value<int> remoteUpdatedAt,
      required int syncedAt,
    });
typedef $$AnilistMediaListCacheTableUpdateCompanionBuilder =
    AnilistMediaListCacheCompanion Function({
      Value<int> anilistMangaId,
      Value<int> anilistUserId,
      Value<int> entryId,
      Value<String> status,
      Value<int> progress,
      Value<int> repeatCount,
      Value<int> remoteUpdatedAt,
      Value<int> syncedAt,
    });

final class $$AnilistMediaListCacheTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $AnilistMediaListCacheTable,
          AnilistMediaListCacheRow
        > {
  $$AnilistMediaListCacheTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'anilist_media_list_cache__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnilistMediaListCacheTableFilterComposer
    extends Composer<_$KumoDatabase, $AnilistMediaListCacheTable> {
  $$AnilistMediaListCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get anilistUserId => $composableBuilder(
    column: $table.anilistUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnilistMediaListCacheTableOrderingComposer
    extends Composer<_$KumoDatabase, $AnilistMediaListCacheTable> {
  $$AnilistMediaListCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get anilistUserId => $composableBuilder(
    column: $table.anilistUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnilistMediaListCacheTableAnnotationComposer
    extends Composer<_$KumoDatabase, $AnilistMediaListCacheTable> {
  $$AnilistMediaListCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get anilistUserId => $composableBuilder(
    column: $table.anilistUserId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnilistMediaListCacheTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $AnilistMediaListCacheTable,
          AnilistMediaListCacheRow,
          $$AnilistMediaListCacheTableFilterComposer,
          $$AnilistMediaListCacheTableOrderingComposer,
          $$AnilistMediaListCacheTableAnnotationComposer,
          $$AnilistMediaListCacheTableCreateCompanionBuilder,
          $$AnilistMediaListCacheTableUpdateCompanionBuilder,
          (AnilistMediaListCacheRow, $$AnilistMediaListCacheTableReferences),
          AnilistMediaListCacheRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$AnilistMediaListCacheTableTableManager(
    _$KumoDatabase db,
    $AnilistMediaListCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnilistMediaListCacheTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AnilistMediaListCacheTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AnilistMediaListCacheTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<int> anilistUserId = const Value.absent(),
                Value<int> entryId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> remoteUpdatedAt = const Value.absent(),
                Value<int> syncedAt = const Value.absent(),
              }) => AnilistMediaListCacheCompanion(
                anilistMangaId: anilistMangaId,
                anilistUserId: anilistUserId,
                entryId: entryId,
                status: status,
                progress: progress,
                repeatCount: repeatCount,
                remoteUpdatedAt: remoteUpdatedAt,
                syncedAt: syncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required int anilistUserId,
                required int entryId,
                required String status,
                Value<int> progress = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> remoteUpdatedAt = const Value.absent(),
                required int syncedAt,
              }) => AnilistMediaListCacheCompanion.insert(
                anilistMangaId: anilistMangaId,
                anilistUserId: anilistUserId,
                entryId: entryId,
                status: status,
                progress: progress,
                repeatCount: repeatCount,
                remoteUpdatedAt: remoteUpdatedAt,
                syncedAt: syncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AnilistMediaListCacheTable,
                    AnilistMediaListCacheRow
                  >(table),
                  $$AnilistMediaListCacheTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$AnilistMediaListCacheTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$AnilistMediaListCacheTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AnilistMediaListCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $AnilistMediaListCacheTable,
      AnilistMediaListCacheRow,
      $$AnilistMediaListCacheTableFilterComposer,
      $$AnilistMediaListCacheTableOrderingComposer,
      $$AnilistMediaListCacheTableAnnotationComposer,
      $$AnilistMediaListCacheTableCreateCompanionBuilder,
      $$AnilistMediaListCacheTableUpdateCompanionBuilder,
      (AnilistMediaListCacheRow, $$AnilistMediaListCacheTableReferences),
      AnilistMediaListCacheRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$PendingSyncMutationsTableCreateCompanionBuilder =
    PendingSyncMutationsCompanion Function({
      required int anilistMangaId,
      required String mutationType,
      required String payloadJson,
      Value<String> queueStatus,
      Value<int> retryCount,
      Value<int> nextRetryAt,
      Value<String?> lastError,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$PendingSyncMutationsTableUpdateCompanionBuilder =
    PendingSyncMutationsCompanion Function({
      Value<int> anilistMangaId,
      Value<String> mutationType,
      Value<String> payloadJson,
      Value<String> queueStatus,
      Value<int> retryCount,
      Value<int> nextRetryAt,
      Value<String?> lastError,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$PendingSyncMutationsTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $PendingSyncMutationsTable,
          PendingSyncMutationRow
        > {
  $$PendingSyncMutationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'pending_sync_mutations__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PendingSyncMutationsTableFilterComposer
    extends Composer<_$KumoDatabase, $PendingSyncMutationsTable> {
  $$PendingSyncMutationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mutationType => $composableBuilder(
    column: $table.mutationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queueStatus => $composableBuilder(
    column: $table.queueStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingSyncMutationsTableOrderingComposer
    extends Composer<_$KumoDatabase, $PendingSyncMutationsTable> {
  $$PendingSyncMutationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mutationType => $composableBuilder(
    column: $table.mutationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queueStatus => $composableBuilder(
    column: $table.queueStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingSyncMutationsTableAnnotationComposer
    extends Composer<_$KumoDatabase, $PendingSyncMutationsTable> {
  $$PendingSyncMutationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mutationType => $composableBuilder(
    column: $table.mutationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get queueStatus => $composableBuilder(
    column: $table.queueStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextRetryAt => $composableBuilder(
    column: $table.nextRetryAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingSyncMutationsTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $PendingSyncMutationsTable,
          PendingSyncMutationRow,
          $$PendingSyncMutationsTableFilterComposer,
          $$PendingSyncMutationsTableOrderingComposer,
          $$PendingSyncMutationsTableAnnotationComposer,
          $$PendingSyncMutationsTableCreateCompanionBuilder,
          $$PendingSyncMutationsTableUpdateCompanionBuilder,
          (PendingSyncMutationRow, $$PendingSyncMutationsTableReferences),
          PendingSyncMutationRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$PendingSyncMutationsTableTableManager(
    _$KumoDatabase db,
    $PendingSyncMutationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSyncMutationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSyncMutationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingSyncMutationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> mutationType = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> queueStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSyncMutationsCompanion(
                anilistMangaId: anilistMangaId,
                mutationType: mutationType,
                payloadJson: payloadJson,
                queueStatus: queueStatus,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int anilistMangaId,
                required String mutationType,
                required String payloadJson,
                Value<String> queueStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<int> nextRetryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PendingSyncMutationsCompanion.insert(
                anilistMangaId: anilistMangaId,
                mutationType: mutationType,
                payloadJson: payloadJson,
                queueStatus: queueStatus,
                retryCount: retryCount,
                nextRetryAt: nextRetryAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PendingSyncMutationsTable,
                    PendingSyncMutationRow
                  >(table),
                  $$PendingSyncMutationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$PendingSyncMutationsTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$PendingSyncMutationsTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PendingSyncMutationsTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $PendingSyncMutationsTable,
      PendingSyncMutationRow,
      $$PendingSyncMutationsTableFilterComposer,
      $$PendingSyncMutationsTableOrderingComposer,
      $$PendingSyncMutationsTableAnnotationComposer,
      $$PendingSyncMutationsTableCreateCompanionBuilder,
      $$PendingSyncMutationsTableUpdateCompanionBuilder,
      (PendingSyncMutationRow, $$PendingSyncMutationsTableReferences),
      PendingSyncMutationRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$ChapterUpdateStatesTableCreateCompanionBuilder =
    ChapterUpdateStatesCompanion Function({
      Value<int> anilistMangaId,
      required String sourceId,
      required String lastKnownChapterId,
      Value<double?> lastKnownNumericNumber,
      Value<String> knownChapterIdsJson,
      required int lastCheckedAt,
      Value<int?> lastNotifiedAt,
    });
typedef $$ChapterUpdateStatesTableUpdateCompanionBuilder =
    ChapterUpdateStatesCompanion Function({
      Value<int> anilistMangaId,
      Value<String> sourceId,
      Value<String> lastKnownChapterId,
      Value<double?> lastKnownNumericNumber,
      Value<String> knownChapterIdsJson,
      Value<int> lastCheckedAt,
      Value<int?> lastNotifiedAt,
    });

final class $$ChapterUpdateStatesTableReferences
    extends
        BaseReferences<
          _$KumoDatabase,
          $ChapterUpdateStatesTable,
          ChapterUpdateStateRow
        > {
  $$ChapterUpdateStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MangasTable _anilistMangaIdTable(_$KumoDatabase db) =>
      db.mangas.createAlias(
        'chapter_update_state__anilist_manga_id__mangas__anilist_manga_id',
      );

  $$MangasTableProcessedTableManager get anilistMangaId {
    final $_column = $_itemColumn<int>('anilist_manga_id')!;

    final manager = $$MangasTableTableManager(
      $_db,
      $_db.mangas,
    ).filter((f) => f.anilistMangaId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anilistMangaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChapterUpdateStatesTableFilterComposer
    extends Composer<_$KumoDatabase, $ChapterUpdateStatesTable> {
  $$ChapterUpdateStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownChapterId => $composableBuilder(
    column: $table.lastKnownChapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastKnownNumericNumber => $composableBuilder(
    column: $table.lastKnownNumericNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownChapterIdsJson => $composableBuilder(
    column: $table.knownChapterIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MangasTableFilterComposer get anilistMangaId {
    final $$MangasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableFilterComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterUpdateStatesTableOrderingComposer
    extends Composer<_$KumoDatabase, $ChapterUpdateStatesTable> {
  $$ChapterUpdateStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownChapterId => $composableBuilder(
    column: $table.lastKnownChapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastKnownNumericNumber => $composableBuilder(
    column: $table.lastKnownNumericNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownChapterIdsJson => $composableBuilder(
    column: $table.knownChapterIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MangasTableOrderingComposer get anilistMangaId {
    final $$MangasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableOrderingComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterUpdateStatesTableAnnotationComposer
    extends Composer<_$KumoDatabase, $ChapterUpdateStatesTable> {
  $$ChapterUpdateStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get lastKnownChapterId => $composableBuilder(
    column: $table.lastKnownChapterId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastKnownNumericNumber => $composableBuilder(
    column: $table.lastKnownNumericNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get knownChapterIdsJson => $composableBuilder(
    column: $table.knownChapterIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCheckedAt => $composableBuilder(
    column: $table.lastCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => column,
  );

  $$MangasTableAnnotationComposer get anilistMangaId {
    final $$MangasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anilistMangaId,
      referencedTable: $db.mangas,
      getReferencedColumn: (t) => t.anilistMangaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MangasTableAnnotationComposer(
            $db: $db,
            $table: $db.mangas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterUpdateStatesTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $ChapterUpdateStatesTable,
          ChapterUpdateStateRow,
          $$ChapterUpdateStatesTableFilterComposer,
          $$ChapterUpdateStatesTableOrderingComposer,
          $$ChapterUpdateStatesTableAnnotationComposer,
          $$ChapterUpdateStatesTableCreateCompanionBuilder,
          $$ChapterUpdateStatesTableUpdateCompanionBuilder,
          (ChapterUpdateStateRow, $$ChapterUpdateStatesTableReferences),
          ChapterUpdateStateRow,
          PrefetchHooks Function({bool anilistMangaId})
        > {
  $$ChapterUpdateStatesTableTableManager(
    _$KumoDatabase db,
    $ChapterUpdateStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterUpdateStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterUpdateStatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChapterUpdateStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> lastKnownChapterId = const Value.absent(),
                Value<double?> lastKnownNumericNumber = const Value.absent(),
                Value<String> knownChapterIdsJson = const Value.absent(),
                Value<int> lastCheckedAt = const Value.absent(),
                Value<int?> lastNotifiedAt = const Value.absent(),
              }) => ChapterUpdateStatesCompanion(
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                lastKnownChapterId: lastKnownChapterId,
                lastKnownNumericNumber: lastKnownNumericNumber,
                knownChapterIdsJson: knownChapterIdsJson,
                lastCheckedAt: lastCheckedAt,
                lastNotifiedAt: lastNotifiedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> anilistMangaId = const Value.absent(),
                required String sourceId,
                required String lastKnownChapterId,
                Value<double?> lastKnownNumericNumber = const Value.absent(),
                Value<String> knownChapterIdsJson = const Value.absent(),
                required int lastCheckedAt,
                Value<int?> lastNotifiedAt = const Value.absent(),
              }) => ChapterUpdateStatesCompanion.insert(
                anilistMangaId: anilistMangaId,
                sourceId: sourceId,
                lastKnownChapterId: lastKnownChapterId,
                lastKnownNumericNumber: lastKnownNumericNumber,
                knownChapterIdsJson: knownChapterIdsJson,
                lastCheckedAt: lastCheckedAt,
                lastNotifiedAt: lastNotifiedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChapterUpdateStatesTable, ChapterUpdateStateRow>(
                    table,
                  ),
                  $$ChapterUpdateStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anilistMangaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (anilistMangaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.anilistMangaId,
                                referencedTable:
                                    $$ChapterUpdateStatesTableReferences
                                        ._anilistMangaIdTable(db),
                                referencedColumn:
                                    $$ChapterUpdateStatesTableReferences
                                        ._anilistMangaIdTable(db)
                                        .anilistMangaId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChapterUpdateStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $ChapterUpdateStatesTable,
      ChapterUpdateStateRow,
      $$ChapterUpdateStatesTableFilterComposer,
      $$ChapterUpdateStatesTableOrderingComposer,
      $$ChapterUpdateStatesTableAnnotationComposer,
      $$ChapterUpdateStatesTableCreateCompanionBuilder,
      $$ChapterUpdateStatesTableUpdateCompanionBuilder,
      (ChapterUpdateStateRow, $$ChapterUpdateStatesTableReferences),
      ChapterUpdateStateRow,
      PrefetchHooks Function({bool anilistMangaId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String settingKey,
      required String settingValue,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> settingKey,
      Value<String> settingValue,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$KumoDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$KumoDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$KumoDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$KumoDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$KumoDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$KumoDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> settingKey = const Value.absent(),
                Value<String> settingValue = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                settingKey: settingKey,
                settingValue: settingValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String settingKey,
                required String settingValue,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                settingKey: settingKey,
                settingValue: settingValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$KumoDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$KumoDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$KumoDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $KumoDatabaseManager {
  final _$KumoDatabase _db;
  $KumoDatabaseManager(this._db);
  $$MangasTableTableManager get mangas =>
      $$MangasTableTableManager(_db, _db.mangas);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$RecentlyReadTableTableManager get recentlyRead =>
      $$RecentlyReadTableTableManager(_db, _db.recentlyRead);
  $$ReadingProgressEntriesTableTableManager get readingProgressEntries =>
      $$ReadingProgressEntriesTableTableManager(
        _db,
        _db.readingProgressEntries,
      );
  $$ReadChaptersTableTableManager get readChapters =>
      $$ReadChaptersTableTableManager(_db, _db.readChapters);
  $$SourceConfigurationsTableTableManager get sourceConfigurations =>
      $$SourceConfigurationsTableTableManager(_db, _db.sourceConfigurations);
  $$SourceAssociationsTableTableManager get sourceAssociations =>
      $$SourceAssociationsTableTableManager(_db, _db.sourceAssociations);
  $$DownloadTasksTableTableManager get downloadTasks =>
      $$DownloadTasksTableTableManager(_db, _db.downloadTasks);
  $$DownloadedChaptersTableTableManager get downloadedChapters =>
      $$DownloadedChaptersTableTableManager(_db, _db.downloadedChapters);
  $$AnilistMediaListCacheTableTableManager get anilistMediaListCache =>
      $$AnilistMediaListCacheTableTableManager(_db, _db.anilistMediaListCache);
  $$PendingSyncMutationsTableTableManager get pendingSyncMutations =>
      $$PendingSyncMutationsTableTableManager(_db, _db.pendingSyncMutations);
  $$ChapterUpdateStatesTableTableManager get chapterUpdateStates =>
      $$ChapterUpdateStatesTableTableManager(_db, _db.chapterUpdateStates);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
