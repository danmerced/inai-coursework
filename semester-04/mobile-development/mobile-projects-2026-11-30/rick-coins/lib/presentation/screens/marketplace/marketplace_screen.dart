import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/marketplace_models.dart';
import '../../../state/app_scope.dart';
import '../../../state/marketplace_controller.dart';
import '../../widgets/content_cover_art.dart';
import 'pdf_reader_sheet.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openReader(ContentItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PdfReaderSheet(item: item),
    );
  }

  void _showPublishDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '30');
    final previewCtrl = TextEditingController();
    ContentCategory category = ContentCategory.scripts;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Опубликовать свой PDF-лот',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'За публикацию в Цитадели ты сразу получишь бонус +15 RC!',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Название сценария / чертежа',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Краткое описание',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Цена в RickCoins (RC)',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ContentCategory.values.map((cat) {
                    return ChoiceChip(
                      label: Text(cat.label),
                      selected: category == cat,
                      onSelected: (_) => setModalState(() => category = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: previewCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Текст 1-й страницы (для превью)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final price = double.tryParse(priceCtrl.text) ?? 20.0;
                    if (titleCtrl.text.trim().length < 3) return;
                    AppScope.of(context).marketplace.publishContent(
                          title: titleCtrl.text,
                          description: descCtrl.text.isEmpty
                              ? 'Авторский PDF-материал из измерения C-137.'
                              : descCtrl.text,
                          category: category,
                          priceRc: price.clamp(5, 500).toDouble(),
                          firstPageText: previewCtrl.text.isEmpty
                              ? 'ИНТ. ГАРАЖ — НОЧЬ. Начало нового безумного приключения...'
                              : previewCtrl.text,
                        );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Лот опубликован! Начислен грант +15.00 RC'),
                      ),
                    );
                  },
                  child: const Text('Опубликовать (+15 RC)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final market = app.marketplace;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([market, app.wallet]),
      builder: (context, _) {
        final items = market.filteredItems;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Маркетплейс PDF'),
            actions: [
              PopupMenuButton<MarketSort>(
                icon: const Icon(Icons.sort_rounded),
                initialValue: market.sort,
                onSelected: market.setSort,
                itemBuilder: (_) => MarketSort.values
                    .map(
                      (s) => PopupMenuItem(
                        value: s,
                        child: Text(s.label),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showPublishDialog,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Выставить PDF'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: SearchBar(
                  controller: _searchCtrl,
                  hintText: 'Поиск сценариев, чертежей, авторов...',
                  leading: const Icon(Icons.search_rounded),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(
                    cs.surfaceContainerHigh,
                  ),
                  onChanged: market.setSearchQuery,
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    FilterChip(
                      label: Text('Моя библиотека (${market.ownedCount})'),
                      avatar: const Icon(Icons.folder_special_rounded, size: 16),
                      selected: market.onlyOwned,
                      onSelected: (_) => market.toggleOnlyOwned(),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Все'),
                      selected: market.selectedCategory == null,
                      onSelected: (_) => market.selectCategory(null),
                    ),
                    const SizedBox(width: 8),
                    ...ContentCategory.values.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(cat.icon, size: 16),
                          label: Text(cat.label),
                          selected: market.selectedCategory == cat,
                          onSelected: (sel) =>
                              market.selectCategory(sel ? cat : null),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 42),
                            const SizedBox(height: 10),
                            const Text('Ничего не найдено'),
                            const SizedBox(height: 8),
                            FilledButton.tonal(
                              onPressed: () {
                                _searchCtrl.clear();
                                market.resetFilters();
                              },
                              child: const Text('Сбросить фильтры'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final owned = market.isOwned(item.id);
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openReader(item),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ContentCoverArt(
                                      item: item,
                                      height: 120,
                                      isOwned: owned,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${item.authorName} · ★ ${item.rating} · ${item.salesCount} покупок',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          owned
                                              ? 'В библиотеке'
                                              : RickFormatters.rc(item.priceRc),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                            color: owned
                                                ? RickColors.portalGreen
                                                : cs.primary,
                                          ),
                                        ),
                                        FilledButton.tonalIcon(
                                          style: FilledButton.styleFrom(
                                            minimumSize: Size.zero,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                          ),
                                          onPressed: () => _openReader(item),
                                          icon: Icon(
                                            owned
                                                ? Icons.menu_book_rounded
                                                : Icons.visibility_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            owned ? 'Читать' : 'Превью PDF',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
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
