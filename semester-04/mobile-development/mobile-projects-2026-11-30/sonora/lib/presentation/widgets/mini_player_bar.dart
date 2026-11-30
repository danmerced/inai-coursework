import 'package:flutter/material.dart';
import '../../state/app_scope.dart';
import 'cover_art.dart';

class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({
    super.key,
    required this.onOpenFullPlayer,
  });

  final VoidCallback onOpenFullPlayer;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.player, app.library]),
      builder: (context, _) {
        final track = app.player.currentTrack;
        if (track == null) return const SizedBox.shrink();

        final liked = app.library.isLiked(track.id);

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Material(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            elevation: 2,
            child: InkWell(
              onTap: onOpenFullPlayer,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                    child: Row(
                      children: [
                        CoverArt(
                          accentColor: track.accentColor,
                          secondaryColor: track.secondaryColor,
                          pattern: track.pattern,
                          size: 44,
                          borderRadius: 10,
                          isPlaying: app.player.isPlaying,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                track.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            liked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: liked ? cs.primary : cs.onSurfaceVariant,
                            size: 21,
                          ),
                          onPressed: () => app.library.toggleLike(track.id),
                        ),
                        IconButton.filledTonal(
                          icon: Icon(
                            app.player.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          onPressed: app.player.togglePlayPause,
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    value: app.player.progress,
                    minHeight: 2.5,
                    backgroundColor: cs.onSurface.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(track.accentColor),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
