import 'package:flutter/material.dart';
import 'package:manga_app/widgets/explore/genre_filter_chip.dart';

class GenreChipsBar extends StatelessWidget {
  const GenreChipsBar({
    super.key,
    required this.genres,
    required this.selectedGenre,
    required this.onGenreSelected,
  });

  final List<String> genres;
  final String? selectedGenre;
  final ValueChanged<String?> onGenreSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: genres.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = genres[index];
          final isSelected = selectedGenre == genre;
          return GenreFilterChip(
            label: genre,
            selected: isSelected,
            onTap: () => onGenreSelected(isSelected ? null : genre),
          );
        },
      ),
    );
  }
}
