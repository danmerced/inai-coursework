import 'package:flutter/material.dart';
import '../../../domain/models/music_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/track_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: app.library,
      builder: (context, _) {
        final results = app.library.filteredTracks;
        final bpm = app.library.bpmRange;

        return Scaffold(
          appBar: AppBar(title: const Text('Поиск и BPM-фильтр')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: SearchBar(
                  controller: _searchCtrl,
                  hintText: 'Трек, артист, альбом или жанр...',
                  leading: const Icon(Icons.search_rounded),
                  trailing: [
                    if (_searchCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          app.library.setSearchQuery('');
                        },
                      ),
                  ],
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor:
                      WidgetStatePropertyAll(cs.surfaceContainerHigh),
                  onChanged: app.library.setSearchQuery,
                ),
              ),

              // Mood FilterChips
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: const Text('Все вайбы'),
                      selected: app.library.selectedMood == null,
                      onSelected: (_) => app.library.selectMood(null),
                    ),
                    const SizedBox(width: 8),
                    ...TrackMood.values.map(
                      (mood) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(mood.icon, size: 17, color: mood.color),
                          label: Text(mood.label),
                          selected: app.library.selectedMood == mood,
                          onSelected: (sel) =>
                              app.library.selectMood(sel ? mood : null),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // BPM Range Slider
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 18, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Темп: ${bpm.start.round()}–${bpm.end.round()} BPM',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        app.library.resetFilters();
                      },
                      child: const Text('Сбросить'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: RangeSlider(
                  values: bpm,
                  min: 65,
                  max: 140,
                  divisions: 15,
                  labels: RangeLabels(
                    '${bpm.start.round()}',
                    '${bpm.end.round()}',
                  ),
                  onChanged: app.library.setBpmRange,
                ),
              ),

              // Results
              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.music_off_rounded,
                              size: 46,
                              color: cs.onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'По заданным параметрам треков нет',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final track = results[index];
                          return TrackTile(
                            track: track,
                            showBpm: true,
                            onTap: () => app.player.playTrack(
                              track,
                              contextQueue: results,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
