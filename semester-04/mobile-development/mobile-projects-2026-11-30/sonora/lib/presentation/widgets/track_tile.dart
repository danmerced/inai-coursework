import 'package:flutter/material.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/music_models.dart';
import '../../state/app_scope.dart';
import 'cover_art.dart';

class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.showBpm = false,
  });

  final Track track;
  final VoidCallback onTap;
  final bool showBpm;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.player, app.library]),
      builder: (context, _) {
        final isCurrent = app.player.currentTrack?.id == track.id;
        final isPlaying = isCurrent && app.player.isPlaying;
        final liked = app.library.isLiked(track.id);
        final downloaded = app.library.isDownloaded(track.id);

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          onTap: onTap,
          leading: CoverArt(
            accentColor: track.accentColor,
            secondaryColor: track.secondaryColor,
            pattern: track.pattern,
            size: 52,
            borderRadius: 12,
            isPlaying: isPlaying,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                    color: isCurrent ? cs.primary : cs.onSurface,
                  ),
                ),
              ),
              if (track.isExplicit)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'E',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
          subtitle: Row(
            children: [
              if (downloaded) ...[
                Icon(Icons.offline_pin_rounded, size: 14, color: cs.primary),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  showBpm
                      ? '${track.artist} · ${track.bpm} BPM'
                      : '${track.artist} · ${MusicFormatters.duration(track.duration)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: liked ? cs.primary : cs.onSurfaceVariant,
                  size: 21,
                ),
                onPressed: () => app.library.toggleLike(track.id),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded, color: cs.onSurfaceVariant, size: 20),
                onSelected: (value) {
                  if (value == 'next') {
                    app.player.playNext(track);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('«${track.title}» сыграет следующим')),
                    );
                  } else if (value == 'queue') {
                    app.player.addToQueue(track);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Добавлено в очередь: ${track.title}')),
                    );
                  } else if (value == 'offline') {
                    app.library.toggleDownload(track.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          downloaded
                              ? 'Удалено из офлайн-кэша'
                              : 'Сохранено в офлайн-кэш',
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'next',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.queue_play_next_rounded),
                      title: Text('Воспроизвести следующим'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'queue',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.add_to_queue_rounded),
                      title: Text('Добавить в очередь'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'offline',
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        downloaded
                            ? Icons.delete_outline_rounded
                            : Icons.download_for_offline_outlined,
                      ),
                      title: Text(
                        downloaded ? 'Удалить из офлайна' : 'Скачать в офлайн',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
