enum ReadingDirection {
  ltr('ltr'),
  rtl('rtl'),
  webtoon('webtoon');

  const ReadingDirection(this.storageValue);

  final String storageValue;

  static ReadingDirection fromStorage(String? value) {
    for (final item in values) {
      if (item.storageValue == value) return item;
    }
    return ReadingDirection.rtl;
  }

  static ReadingDirection fromLegacyIndex(int? index) {
    if (index == null || index < 0 || index >= values.length) {
      return ReadingDirection.rtl;
    }
    return values[index];
  }
}

enum ImageFitMode {
  width('width'),
  height('height'),
  contain('contain'),
  original('original');

  const ImageFitMode(this.storageValue);

  final String storageValue;

  static ImageFitMode fromStorage(String? value) {
    for (final item in values) {
      if (item.storageValue == value) return item;
    }
    return ImageFitMode.contain;
  }

  static ImageFitMode fromLegacyIndex(int? index) {
    if (index == null || index < 0 || index >= values.length) {
      return ImageFitMode.contain;
    }
    return values[index];
  }
}

enum AutoCleanupMode {
  disabled(0),
  afterRead(1),
  delayed(2);

  const AutoCleanupMode(this.code);

  final int code;

  static AutoCleanupMode fromCode(int? code) {
    for (final item in values) {
      if (item.code == code) return item;
    }
    return AutoCleanupMode.disabled;
  }
}

enum ChapterSortOrder {
  descending('descending'),
  ascending('ascending');

  const ChapterSortOrder(this.storageValue);

  final String storageValue;

  static ChapterSortOrder fromStorage(String? value) {
    for (final item in values) {
      if (item.storageValue == value) return item;
    }
    return ChapterSortOrder.descending;
  }
}
