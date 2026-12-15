import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/catalogue_filter_options.dart';
import 'package:manga_app/models/library_filter_options.dart';
import 'package:manga_app/widgets/shared/filter_sheet_scaffold.dart';

/// Filtres avancés de la Bibliothèque (`M-01`) : statut de parution,
/// chapitres à rattraper, format et genres (libellés français).
class LibraryFilterSheet extends StatefulWidget {
  const LibraryFilterSheet({
    super.key,
    required this.currentFilters,
    required this.onFiltersChanged,
    this.availableGenres = const <String>[],
  });

  final LibraryFilterOptions currentFilters;
  final ValueChanged<LibraryFilterOptions> onFiltersChanged;

  /// Genres présents dans la bibliothèque (clés API AniList).
  final List<String> availableGenres;

  @override
  State<LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends State<LibraryFilterSheet> {
  late LibraryFilterOptions _draft = widget.currentFilters;

  void _update(LibraryFilterOptions next) => setState(() => _draft = next);

  void _apply() {
    widget.onFiltersChanged(_draft);
    Navigator.of(context).pop();
  }

  Set<T> _toggled<T>(Set<T> source, T value) {
    final next = Set<T>.of(source);
    if (!next.remove(value)) next.add(value);
    return next;
  }

  @override
  Widget build(BuildContext context) {
    return FilterSheetScaffold(
      title: 'Filtres avancés',
      onReset: _draft.hasActiveFilters ? () => _update(_draft.cleared()) : null,
      onApply: _apply,
      children: [
        FilterSection(
          title: 'Statut de parution',
          chips: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: _draft.releaseStatus == null,
              onSelected: (_) =>
                  _update(_draft.copyWith(clearReleaseStatus: true)),
            ),
            for (final status in LibraryReleaseStatus.values)
              ChoiceChip(
                label: Text(status.label),
                selected: _draft.releaseStatus == status,
                onSelected: (_) =>
                    _update(_draft.copyWith(releaseStatus: status)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Chapitres non lus à rattraper'),
          subtitle: const Text('Séries commencées avec des sorties à lire'),
          value: _draft.onlyUnread,
          onChanged: (value) => _update(_draft.copyWith(onlyUnread: value)),
        ),
        FilterSection(
          title: 'Format',
          chips: [
            for (final format in LibraryFormat.values)
              FilterChip(
                label: Text(format.label),
                selected: _draft.formats.contains(format),
                onSelected: (_) => _update(
                  _draft.copyWith(formats: _toggled(_draft.formats, format)),
                ),
              ),
          ],
        ),
        if (widget.availableGenres.isNotEmpty)
          FilterSection(
            title: 'Genres',
            chips: [
              for (final genre in widget.availableGenres)
                FilterChip(
                  label: Text(genreLabelFr(genre)),
                  selected: _draft.genres.contains(genre),
                  onSelected: (_) => _update(
                    _draft.copyWith(genres: _toggled(_draft.genres, genre)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
