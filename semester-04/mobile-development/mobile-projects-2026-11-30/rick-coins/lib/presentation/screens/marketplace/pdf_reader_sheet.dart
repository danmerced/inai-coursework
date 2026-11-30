import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/marketplace_models.dart';
import '../../../state/app_scope.dart';
import '../../widgets/content_cover_art.dart';

class PdfReaderSheet extends StatelessWidget {
  const PdfReaderSheet({super.key, required this.item});

  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([app.marketplace, app.wallet]),
      builder: (context, _) {
        final isOwned = app.marketplace.isOwned(item.id);

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          builder: (context, scrollCtrl) {
            return SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      children: [
                        ContentCoverArt(
                          item: item,
                          height: 150,
                          isOwned: isOwned,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          item.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Автор: ${item.authorName} (${item.authorDimension}) · ${item.fileSizeLabel}',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(item.description),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            const Icon(Icons.picture_as_pdf_rounded, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              isOwned
                                  ? 'Полный доступ (${item.pagesCount} стр.)'
                                  : 'Бесплатное превью (стр. 1 из ${item.pagesCount})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Render PDF pages (Page 1 always unlocked, rest locked until purchased)
                        ...item.pages.map((page) {
                          final locked = !isOwned && page.pageNumber > 1;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: locked
                                    ? Column(
                                        children: [
                                          const Icon(
                                            Icons.lock_rounded,
                                            size: 32,
                                            color: RickColors.portalGreen,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Страница ${page.pageNumber} скрыта за порталом',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Купите PDF за ${RickFormatters.rc(item.priceRc)}, чтобы открыть весь материал.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: cs.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'СТР. ${page.pageNumber} · ${page.heading}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: item.category.color,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            page.body,
                                            style: const TextStyle(
                                              height: 1.45,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  // Bottom Purchase Bar
                  if (!isOwned)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                      child: FilledButton.icon(
                        onPressed: () {
                          final err = app.marketplace.purchaseItem(item);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  err ?? 'PDF разблокирован и добавлен в библиотеку!',
                                ),
                              ),
                            );
                        },
                        icon: const Icon(Icons.lock_open_rounded),
                        label: Text(
                          'Купить PDF за ${RickFormatters.rc(item.priceRc)}',
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
