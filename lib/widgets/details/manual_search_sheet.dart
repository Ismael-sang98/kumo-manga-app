import 'package:flutter/material.dart';
import 'package:manga_app/domain/models/source_matching.dart';
import 'package:manga_app/manga_sama_provider.dart';
import 'package:manga_app/models/anilist_manga.dart';
import 'package:manga_app/providers/library_provider.dart';
import 'package:manga_app/providers/manga_source_provider.dart';
import 'package:provider/provider.dart';

class ManualSearchSheet extends StatefulWidget {
  const ManualSearchSheet({
    super.key,
    required this.anilistManga,
    required this.onAssociationCreated,
  });

  final AnilistManga anilistManga;
  final VoidCallback onAssociationCreated;

  @override
  State<ManualSearchSheet> createState() => _ManualSearchSheetState();
}

class _ManualSearchSheetState extends State<ManualSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<SourceMangaCandidate> _searchResults = [];
  List<int> _searchChaptersCount = [];
  bool _isSearching = false;
  String? _searchError;
  MangaLanguage _selectedLanguage = MangaLanguage.vf;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = context.read<MangaSourceProvider>().preferredLanguage;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
      _searchResults = [];
      _searchChaptersCount = [];
    });

    try {
      final sourceProvider = context.read<MangaSourceProvider>();
      await sourceProvider.initialized;

      final results = await sourceProvider.searchManual(
        query: query,
        language: _selectedLanguage,
      );
      final filtered = <SourceMangaCandidate>[];
      final counts = <int>[];

      for (final res in results) {
        if (res.language != _selectedLanguage) continue;
        try {
          final chapters = await sourceProvider.findChaptersForCandidate(res);
          if (chapters.isNotEmpty) {
            filtered.add(res);
            counts.add(chapters.length);
          }
        } catch (_) {
          // Ignore errors for a specific candidate.
        }
      }

      if (!mounted) return;
      setState(() {
        _searchResults = filtered;
        _searchChaptersCount = counts;
        _isSearching = false;
        if (filtered.isEmpty) {
          _searchError = 'Aucun manga compatible trouvé.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchError = error.toString();
      });
    }
  }

  Future<void> _confirmSelection(
    SourceMangaCandidate result,
    int count,
    String sourceLabel,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer l\'association'),
        content: Text(
          'Voulez-vous associer :\n\n'
          '${widget.anilistManga.titleRomaji}\n'
          'avec\n'
          '${result.title} ($sourceLabel • $count chapitres) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final library = context.read<LibraryProvider>();
    final sourceProvider = context.read<MangaSourceProvider>();
    final association = ManualAssociation(
      sourceId: result.sourceId,
      title: result.title,
      fichePath: result.sourceId == 'mangadex'
          ? result.id
          : result.catalogueUrl.path,
      readerPath: result.readerUrl.path,
      language: result.language == MangaLanguage.vf ? 'vf' : 'va',
      isUserConfirmed: true,
    );
    await library.saveDetailedManualLink(
      widget.anilistManga.id.toString(),
      association,
    );
    await sourceProvider.saveAssociation(
      widget.anilistManga.id,
      association,
      manga: widget.anilistManga,
    );
    if (!mounted) return;
    Navigator.pop(context);
    widget.onAssociationCreated();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Associer manuellement',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Text(
            'Titre original : ${widget.anilistManga.titleRomaji}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Nom sur la source...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _performSearch(),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<MangaLanguage>(
                value: _selectedLanguage,
                items: const [
                  DropdownMenuItem(value: MangaLanguage.vf, child: Text('VF')),
                  DropdownMenuItem(value: MangaLanguage.va, child: Text('VA')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedLanguage = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isSearching ? null : _performSearch,
            child: const Text('Rechercher'),
          ),
          const SizedBox(height: 16),
          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_searchError != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _searchError!,
                style: TextStyle(color: colorScheme.error),
                textAlign: TextAlign.center,
              ),
            )
          else if (_searchResults.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final result = _searchResults[index];
                  final count = _searchChaptersCount[index];
                  final sourceLabel = result.sourceId == 'mangadex'
                      ? 'MangaDex'
                      : 'Anime-Sama';
                  return ListTile(
                    title: Text(result.title),
                    subtitle: Text(
                      '$sourceLabel • ${result.language == MangaLanguage.vf ? "VF" : "VA"} • $count chapitres\n${result.catalogueUrl.path}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: () =>
                          _confirmSelection(result, count, sourceLabel),
                      child: const Text('Sélectionner'),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
