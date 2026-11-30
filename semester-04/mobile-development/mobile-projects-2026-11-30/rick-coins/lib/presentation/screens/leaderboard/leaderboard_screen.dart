import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/app_scope.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _byAuthors = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.exchange, app.wallet, app.marketplace]),
      builder: (context, _) {
        final entries = app.marketplace.buildLeaderboard(
          exchange: app.exchange,
          byAuthors: _byAuthors,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Рейтинг мультивселенной'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: false,
                    label: Text('Топ трейдеров'),
                    icon: Icon(Icons.trending_up_rounded),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Топ авторов PDF'),
                    icon: Icon(Icons.auto_stories_rounded),
                  ),
                ],
                selected: {_byAuthors},
                onSelectionChanged: (v) => setState(() => _byAuthors = v.first),
              ),
              const SizedBox(height: 16),
              ...entries.asMap().entries.map((mapEntry) {
                final rank = mapEntry.key + 1;
                final item = mapEntry.value;
                final isTop3 = rank <= 3;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: item.isCurrentUser
                            ? RickColors.portalGreen
                            : cs.outlineVariant.withValues(alpha: 0.5),
                        width: item.isCurrentUser ? 1.8 : 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: item.accentColor.withValues(alpha: 0.2),
                        child: Text(
                          '#$rank',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: isTop3 ? item.accentColor : cs.onSurface,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: item.accentColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.dimension,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: item.accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        _byAuthors
                            ? '${item.badge} · ${item.publishedCount} PDF'
                            : '${item.badge} · ${RickFormatters.rc(item.portfolioRc, decimals: 0)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      trailing: Text(
                        _byAuthors
                            ? RickFormatters.rc(item.authorEarnedRc, decimals: 0)
                            : RickFormatters.percent(item.pnlPercent),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                          color: _byAuthors
                              ? RickColors.rickCyan
                              : (item.pnlPercent >= 0
                                  ? RickColors.portalGreen
                                  : RickColors.dangerRed),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
