import 'package:flutter/material.dart';
import '../../../state/app_scope.dart';
import '../../widgets/cover_art.dart';
import '../../widgets/track_tile.dart';
import '../details/collection_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  Future<void> _showCreatePlaylistSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool collaborative = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Новый плейлист',
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  hintText: 'Например: Для защиты курсовой',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  hintText: 'Настроение или заметка',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Совместный плейлист'),
                subtitle: const Text('Друзья смогут добавлять треки'),
                value: collaborative,
                onChanged: (v) => setSheetState(() => collaborative = v),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  AppScope.of(context).library.createPlaylist(
                        title: titleCtrl.text,
                        description: descCtrl.text,
                        isCollaborative: collaborative,
                      );
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.playlist_add_rounded),
                label: const Text('Создать плейлист'),
              ),
            ],
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: app.library,
      builder: (context, _) {
        final liked = app.library.likedTracks;
        final downloaded = app.library.downloadedTracks;
        final playlists = app.library.playlists;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Медиатека'),
            actions: [
              IconButton(
                tooltip: 'Создать плейлист',
                icon: const Icon(Icons.add_rounded),
                onPressed: () => _showCreatePlaylistSheet(context),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Offline Mode Banner
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Card(
                  child: SwitchListTile(
                    secondary: Icon(
                      Icons.offline_pin_rounded,
                      color: cs.primary,
                    ),
                    title: const Text(
                      'Офлайн-режим',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'В кэше сохранено треков: ${downloaded.length}',
                    ),
                    value: app.library.offlineModeOnly,
                    onChanged: app.library.setOfflineModeOnly,
                  ),
                ),
              ),

              // Playlists
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                child: Text(
                  'Мои плейлисты',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              ...playlists.map(
                (pl) => ListTile(
                  leading: CoverArt(
                    accentColor: pl.accentColor,
                    secondaryColor: pl.secondaryColor,
                    pattern: pl.pattern,
                    size: 52,
                    borderRadius: 12,
                    icon: pl.isCollaborative
                        ? Icons.groups_rounded
                        : Icons.queue_music_rounded,
                  ),
                  title: Text(
                    pl.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${pl.trackIds.length} треков · ${pl.description}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CollectionScreen.playlist(pl),
                    ),
                  ),
                ),
              ),

              // Liked Tracks
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                child: Row(
                  children: [
                    Icon(Icons.favorite_rounded, color: cs.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Любимые треки (${liked.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              if (liked.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Ставьте лайки трекам, чтобы они появились здесь.'),
                )
              else
                ...liked.map(
                  (t) => TrackTile(
                    track: t,
                    onTap: () => app.player.playTrack(t, contextQueue: liked),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
