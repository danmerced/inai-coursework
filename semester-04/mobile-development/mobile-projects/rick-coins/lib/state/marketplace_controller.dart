import 'package:flutter/foundation.dart';
import '../core/theme/app_theme.dart';
import '../data/rick_repository.dart';
import '../domain/models/marketplace_models.dart';
import 'exchange_controller.dart';
import 'wallet_controller.dart';

enum MarketSort {
  popular('Популярные'),
  priceAsc('Сначала дешевле'),
  priceDesc('Сначала дороже'),
  rating('Высокий рейтинг');

  const MarketSort(this.label);
  final String label;
}

class MarketplaceController extends ChangeNotifier {
  MarketplaceController(this._repository, this._wallet);

  final RickRepository _repository;
  final WalletController _wallet;

  String _searchQuery = '';
  ContentCategory? _selectedCategory;
  MarketSort _sort = MarketSort.popular;
  bool _onlyOwned = false;

  // User starts with 1 free unlocked guide in library
  final Set<String> _ownedIds = {'pdf_4'};
  double _userAuthorEarnedRc = 120.0;
  int _userPublishedCount = 1;

  String get searchQuery => _searchQuery;
  ContentCategory? get selectedCategory => _selectedCategory;
  MarketSort get sort => _sort;
  bool get onlyOwned => _onlyOwned;
  int get ownedCount => _ownedIds.length;
  double get userAuthorEarnedRc => _userAuthorEarnedRc;
  int get userPublishedCount => _userPublishedCount;

  bool isOwned(String itemId) => _ownedIds.contains(itemId);

  List<ContentItem> get filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    final list = _repository.marketplaceItems.where((item) {
      if (_onlyOwned && !_ownedIds.contains(item.id)) return false;
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchTitle = item.title.toLowerCase().contains(q);
        final matchAuthor = item.authorName.toLowerCase().contains(q);
        final matchDesc = item.description.toLowerCase().contains(q);
        if (!matchTitle && !matchAuthor && !matchDesc) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case MarketSort.popular:
        list.sort((a, b) => b.salesCount.compareTo(a.salesCount));
      case MarketSort.priceAsc:
        list.sort((a, b) => a.priceRc.compareTo(b.priceRc));
      case MarketSort.priceDesc:
        list.sort((a, b) => b.priceRc.compareTo(a.priceRc));
      case MarketSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(ContentCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSort(MarketSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void toggleOnlyOwned() {
    _onlyOwned = !_onlyOwned;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _onlyOwned = false;
    _sort = MarketSort.popular;
    notifyListeners();
  }

  /// Returns null on success, or an error string.
  String? purchaseItem(ContentItem item) {
    if (_ownedIds.contains(item.id)) return null;

    final paid = _wallet.spendRc(
      amount: item.priceRc,
      title: 'Покупка PDF: ${item.title}',
      subtitle: 'Автор: ${item.authorName} (${item.authorDimension})',
    );

    if (!paid) {
      return 'Недостаточно RickCoins! Пополните баланс или купите RC на бирже.';
    }

    _ownedIds.add(item.id);
    final idx =
        _repository.marketplaceItems.indexWhere((element) => element.id == item.id);
    if (idx != -1) {
      _repository.marketplaceItems[idx] =
          item.copyWith(salesCount: item.salesCount + 1);
    }

    notifyListeners();
    return null;
  }

  void publishContent({
    required String title,
    required String description,
    required ContentCategory category,
    required double priceRc,
    required String firstPageText,
  }) {
    final id = 'pdf_user_${DateTime.now().millisecondsSinceEpoch}';
    final item = ContentItem(
      id: id,
      title: title.trim(),
      authorName: 'Ты (C-137)',
      authorDimension: 'C-137',
      description: description.trim(),
      category: category,
      priceRc: priceRc,
      rating: 5.0,
      salesCount: 1,
      fileSizeLabel: 'PDF · 1.2 МБ',
      stampCode: 'USER-${100 + _userPublishedCount}',
      pages: [
        PdfPageData(
          pageNumber: 1,
          heading: 'СТРАНИЦА 1 — ПРЕВЬЮ АВТОРА',
          body: firstPageText.trim(),
        ),
        const PdfPageData(
          pageNumber: 2,
          heading: 'СТРАНИЦА 2 — ОСНОВНОЙ МАТЕРИАЛ',
          body:
              'Полная версия фанатского PDF-материала, опубликованная в маркетплейсе RickCoins. Доступна всем покупателям сразу после оплаты.',
        ),
      ],
    );

    _repository.marketplaceItems.insert(0, item);
    _ownedIds.add(id);
    _userPublishedCount += 1;

    // Instant creator grant for publishing to the Citadel Marketplace
    const double publishBonus = 15.0;
    _userAuthorEarnedRc += publishBonus;
    _wallet.earnRc(
      amount: publishBonus,
      title: 'Бонус автора за публикацию',
      subtitle: item.title,
    );

    notifyListeners();
  }

  List<LeaderboardEntry> buildLeaderboard({
    required ExchangeController exchange,
    required bool byAuthors,
  }) {
    final currentUserEntry = LeaderboardEntry(
      id: 'lb_me',
      name: 'Ты · Трейдер C-137',
      dimension: 'C-137',
      badge: _userPublishedCount > 1 ? 'Автор и трейдер' : 'Восходящая звезда',
      pnlPercent: _wallet.unrealizedPnlPercent(exchange.currentPrice),
      portfolioRc: _wallet.rcBalance,
      authorEarnedRc: _userAuthorEarnedRc,
      publishedCount: _userPublishedCount,
      accentColor: RickColors.portalGreen,
      isCurrentUser: true,
    );

    final all = [..._repository.leaderboard, currentUserEntry];
    if (byAuthors) {
      all.sort((a, b) => b.authorEarnedRc.compareTo(a.authorEarnedRc));
    } else {
      all.sort((a, b) => b.pnlPercent.compareTo(a.pnlPercent));
    }
    return all;
  }
}
