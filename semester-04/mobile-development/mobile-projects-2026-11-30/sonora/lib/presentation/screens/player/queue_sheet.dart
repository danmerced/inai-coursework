import 'package:flutter/material.dart';
import '../../../state/app_scope.dart';
import '../../widgets/cover_art.dart';

class QueueSheet extends StatelessWidget {
  const QueueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: app.player,
      builder: (context, _) {
        final queue = app.player.queue;
        final currentIdx = app.player.currentIndex;

        return SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Row(
                  children: [
                    Icon(Icons.queue_music_rounded, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Очередь (${queue.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    Text(
                      'Перетаскивайте',
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: queue.length,
                  onReorder: app.player.reorderQueue,
                  itemBuilder: (context, index) {
                    final track = queue[index];
                    final isCurrent = index == currentIdx;
                    return ListTile(
                      key: ValueKey('${track.id}_$index'),
                      onTap: () => app.player.playTrack(track),
                      leading: CoverArt(
                        accentColor: track.accentColor,
                        secondaryColor: track.secondaryColor,
                        pattern: track.pattern,
                        size: 46,
                        borderRadius: 10,
                        isPlaying: isCurrent && app.player.isPlaying,
                      ),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w600,
                          color: isCurrent ? cs.primary : cs.onSurface,
                        ),
                      ),
                      subtitle: Text(track.artist),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isCurrent)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 19),
                              onPressed: () =>
                                  app.player.removeFromQueue(index),
                            ),
                          const Icon(Icons.drag_handle_rounded),
                        ],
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
