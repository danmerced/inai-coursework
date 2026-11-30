import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../domain/models/market_models.dart';
import '../domain/models/marketplace_models.dart';
import '../domain/models/wallet_models.dart';

class RickRepository {
  RickRepository() {
    _seed();
  }

  final List<MultiverseEvent> events = [];
  final List<ContentItem> marketplaceItems = [];
  final List<LeaderboardEntry> leaderboard = [];
  final List<TopUpPack> topUpPacks = [];

  void _seed() {
    events.addAll([
      const MultiverseEvent(
        id: 'ev_sauce',
        dimension: 'C-137',
        title: 'Сычуаньский соус вернулся в продажу!',
        description: 'Спрос на RickCoins взлетел по всей Цитадели. Быки скупают стакан.',
        driftImpact: 0.012,
        volatilityBoost: 1.5,
        icon: Icons.local_fire_department_rounded,
        accentColor: RickColors.portalGreen,
      ),
      const MultiverseEvent(
        id: 'ev_council_print',
        dimension: 'Цитадель',
        title: 'Совет Риков напечатал 10B RC',
        description: 'Инфляция ударила по межпространственным биржам. Курс под давлением.',
        driftImpact: -0.013,
        volatilityBoost: 1.6,
        icon: Icons.print_rounded,
        accentColor: RickColors.dangerRed,
      ),
      const MultiverseEvent(
        id: 'ev_portal_glitch',
        dimension: 'J19ζ7',
        title: 'Сбой портальной жидкости',
        description: 'Трейдеры в панике выводят активы в фиат — резкие скачки вверх и вниз.',
        driftImpact: -0.005,
        volatilityBoost: 2.2,
        icon: Icons.science_rounded,
        accentColor: RickColors.cosmicPurple,
      ),
      const MultiverseEvent(
        id: 'ev_squanch',
        dimension: 'Сквонч-9',
        title: 'Сквончи залистил RickCoin на Сквонч-бирже',
        description: 'Приток новой ликвидности из Внешнего Кольца толкает цену вверх.',
        driftImpact: 0.009,
        volatilityBoost: 1.35,
        icon: Icons.rocket_launch_rounded,
        accentColor: RickColors.rickCyan,
      ),
      const MultiverseEvent(
        id: 'ev_fed_zero',
        dimension: 'Земля C-131',
        title: 'Галактическая Федерация обнулила шмекль',
        description: 'Блемфларк стоит 0. Все бегут в децентрализованный RickCoin!',
        driftImpact: 0.015,
        volatilityBoost: 1.8,
        icon: Icons.public_rounded,
        accentColor: RickColors.portalGreen,
      ),
      const MultiverseEvent(
        id: 'ev_evil_morty',
        dimension: 'За пределами КЦК',
        title: 'Злой Морти продал 500 000 RC одним ордером',
        description: 'Крупный кит зафиксировал прибыль. На рынке локальная коррекция.',
        driftImpact: -0.011,
        volatilityBoost: 1.7,
        icon: Icons.warning_amber_rounded,
        accentColor: RickColors.mortyYellow,
      ),
      const MultiverseEvent(
        id: 'ev_meeseeks',
        dimension: 'C-137',
        title: 'Мисиксы освоили алгоритмический трейдинг',
        description: 'Тысячи ботов-Мисиксов стремятся закрыть сделки в плюс и исчезнуть.',
        driftImpact: 0.006,
        volatilityBoost: 1.4,
        icon: Icons.smart_toy_rounded,
        accentColor: RickColors.rickCyan,
      ),
    ]);

    topUpPacks.addAll([
      const TopUpPack(
        id: 'pack_starter',
        title: 'Капля портальной жидкости',
        subtitle: 'Идеально для старта на бирже и первой покупки PDF',
        rcAmount: 50,
        usdCost: 19.99,
        bonusPercent: 0,
        accentColor: RickColors.rickCyan,
      ),
      const TopUpPack(
        id: 'pack_citadel',
        title: 'Чемодан Цитадели',
        subtitle: 'Бонус +12% сверху для активных трейдеров',
        rcAmount: 224,
        usdCost: 79.99,
        bonusPercent: 12,
        accentColor: RickColors.portalGreen,
        isPopular: true,
      ),
      const TopUpPack(
        id: 'pack_mega',
        title: 'Хранилище Кристаллов Калакса',
        subtitle: 'Максимальный стек RickCoins с бонусом +25%',
        rcAmount: 625,
        usdCost: 199.99,
        bonusPercent: 25,
        accentColor: RickColors.cosmicPurple,
      ),
    ]);

    marketplaceItems.addAll([
      const ContentItem(
        id: 'pdf_1',
        title: 'S09E01: Биржа Кристаллов Смерти (Сценарий)',
        authorName: 'Сценарист C-137',
        authorDimension: 'C-137',
        description:
            'Полный фанатский пилот 9-го сезона: Рик запускает собственную криптобиржу, а Джерри случайно становится крупнейшим маркетмейкером.',
        category: ContentCategory.scripts,
        priceRc: 35,
        rating: 4.9,
        salesCount: 412,
        fileSizeLabel: 'PDF · 2.4 МБ',
        stampCode: 'SCRIPT-0901',
        isFeatured: true,
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'АКТ I — ГАРАЖ СМИТОВ (НОЧЬ)',
            body:
                'ИНТ. ГАРАЖ — НОЧЬ.\n\nРик паяет голографический терминал из старого тостера и микро-сингулярности. Над верстаком парит зелёная линия графика.\n\nМОРТИ: Рик, ты опять делаешь финансовую пирамиду?\nРИК: Это не пирамида, Морти, это *отрыжка* многомерный конус ликвидности! Каждый раз, когда кто-то в измерении D-99 покупает кофе, наш RickCoin растёт на три процента.',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'АКТ II — ДЖЕРРИ ЗАХОДИТ С ПЛЕЧОМ 100x',
            body:
                'Джерри заходит в гараж в халате, нажимает на самую большую зелёную кнопку «КУПИТЬ НА ВСЁ» и случайно отправляет ордер через 14 вселенных.\n\nСИСТЕМА: Внимание! Обнаружен кит «Jerry_Apple_Award». Курс RC/USD пробивает стратосферу.\n\nРИК: Не трогай клавиатуру, Джерри! Ты только что выкупил половину экономики Плутона!',
          ),
          PdfPageData(
            pageNumber: 3,
            heading: 'АКТ III — СБРОС РЕАЛЬНОСТИ',
            body:
                'Совет Риков открывает 40 порталов прямо в гостиной. Чтобы спасти семейный ужин, Морти активирует лимитный ордер на продажу за 0.2 секунды до прихода Галактической налоговой.\n\nФИНАЛЬНАЯ СЦЕНА ПОСЛЕ ТИТРОВ: Джерри проверяет телефон — он всё ещё в плюсе на 12 долларов и гордо заказывает пиццу.',
          ),
        ],
      ),
      const ContentItem(
        id: 'pdf_2',
        title: 'Чертёж Портальной пушки Mk.IV (Спецификация)',
        authorName: 'Инженер Цитадели',
        authorDimension: 'Цитадель',
        description:
            'Детальный технический разбор узлов: резервуар жидкости, квантовый селектор координат и калибровка частоты.',
        category: ContentCategory.blueprints,
        priceRc: 50,
        rating: 5.0,
        salesCount: 628,
        fileSizeLabel: 'PDF · 4.1 МБ',
        stampCode: 'BP-PORTAL-04',
        isFeatured: true,
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'РАЗДЕЛ 1 — ОБЩАЯ КОМПОНОВКА',
            body:
                'Корпус: титан-бериллиевый сплав с изоляцией от хроно-утечек.\n\nВерхняя колба содержит 42 мл стабилизированной портальной жидкости (индекс преломления 1.97). Три фронтальных эмиттера фокусируют разрыв пространства на расстоянии от 1.5 до 12 метров.',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'РАЗДЕЛ 2 — КОДИРОВАНИЕ ИЗМЕРЕНИЙ',
            body:
                'Семисегментный дисплей принимает 4-символьный вектор (например, C-137). Внимание: ввод координат за пределами Центральной Конечной Кривой требует снятия заводского предохранителя золотым ключом.',
          ),
          PdfPageData(
            pageNumber: 3,
            heading: 'РАЗДЕЛ 3 — ТЕХНИКА БЕЗОПАСНОСТИ',
            body:
                '1. Никогда не смешивайте портальную жидкость с диетической колой.\n2. При мерцании индикатора жёлтым — немедленно замените кристалл-стабилизатор.\n3. Хранить вдали от Джерри.',
          ),
        ],
      ),
      const ContentItem(
        id: 'pdf_3',
        title: 'Досье: Кто на самом деле создал Кривую?',
        authorName: 'Архивариус КЦК',
        authorDimension: 'Omega-7',
        description:
            'Глубокий анализ всех подсказок из 1–7 сезонов, хронология Злого Морти и карта параллельных Цитаделей.',
        category: ContentCategory.theories,
        priceRc: 25,
        rating: 4.8,
        salesCount: 289,
        fileSizeLabel: 'PDF · 1.8 МБ',
        stampCode: 'LORE-CFC-77',
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'ГЛАВА 1 — ПРИНЦИП ОТБОРА ВСЕЛЕННЫХ',
            body:
                'Центральная Конечная Кривая (CFC) — это не стена из камня, а математический фильтр, изолирующий вселенные, где Рик Санчез является самым умным существом.',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'ГЛАВА 2 — ЗОЛОТОЙ ПОРТАЛ',
            body:
                'Почему портал Злого Морти золотой? В отличие от стандартного зелёного спектра (привязанного к сигнатуре C-137), золотой луч использует независимую частоту пробоя вне индекса Цитадели.',
          ),
        ],
      ),
      const ContentItem(
        id: 'pdf_4',
        title: 'Гид по Межпространственному ТВ: 50 каналов',
        authorName: 'Муравьи-в-Глазах',
        authorDimension: 'TV-404',
        description:
            'Каталог лучших безумных шоу, рекламных роликов и сценариев скетчей из всех измерений.',
        category: ContentCategory.interdimensionalTv,
        priceRc: 18,
        rating: 4.7,
        salesCount: 519,
        fileSizeLabel: 'PDF · 3.0 МБ',
        stampCode: 'ITV-GUIDE-50',
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'КАНАЛ #01 — ДВА БРАТА: РЕЖИССЁРСКАЯ ВЕРСИЯ',
            body:
                'В кинотеатрах измерения B-12: два брата в фургоне, а потом прилетает метеорит, а потом армия старушек, а потом Луна падает на Землю. И это только трейлер!',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'КАНАЛ #14 — НАСТОЯЩИЕ ФАЛЬШИВЫЕ ДВЕРИ',
            body:
                'Устали от дверей, которые действительно куда-то ведут? Заходите в наш шоурум фальшивых дверей! Ни одна не открывается — 100% гарантия тупика.',
          ),
        ],
      ),
      const ContentItem(
        id: 'pdf_5',
        title: 'Комикс-сценарий: Приключение Огурчика на Уолл-Стрит',
        authorName: 'Морти-Трейдер',
        authorDimension: 'C-500A',
        description:
            'Раскадровка 24-страничного спешла, где Огурчик Рик захватывает серверную биржи с помощью скрепки и резинки.',
        category: ContentCategory.scripts,
        priceRc: 42,
        rating: 4.9,
        salesCount: 194,
        fileSizeLabel: 'PDF · 5.2 МБ',
        stampCode: 'PICKLE-WS',
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'ПАНЕЛЬ 1–4: ПАДЕНИЕ В СЕРВЕРНУЮ',
            body:
                'Крупный план: Огурчик Рик катится по вентиляционной шахте прямо в зал высокочастотной торговли. На экране мигают красные свечи.',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'ПАНЕЛЬ 5–8: АРБИТРАЖ НА БАТАРЕЙКАХ',
            body:
                'Собрав экзоскелет из старых видеокарт, Огурчик Рик переписывает ордербук за 40 секунд и обрушивает акции корпорации «Блемфларк Инк.»',
          ),
        ],
      ),
      const ContentItem(
        id: 'pdf_6',
        title: 'Схема сборки Коробки Мисиксов (DIY-гайд)',
        authorName: 'Профессор Сквонч',
        authorDimension: 'D-99',
        description:
            'Как устроена кнопка призыва, ограничения сложности задач и почему нельзя просить скинуть 2 удара в гольфе.',
        category: ContentCategory.blueprints,
        priceRc: 29,
        rating: 4.6,
        salesCount: 340,
        fileSizeLabel: 'PDF · 1.9 МБ',
        stampCode: 'MEESEEKS-01',
        pages: [
          PdfPageData(
            pageNumber: 1,
            heading: 'ЧАСТЬ 1 — ПРОТОКОЛ ВЫЗОВА',
            body:
                'Нажатие центральной клавиши генерирует синюю сущность с одним жизненным циклом. Оптимальное время существования — до 4 часов.',
          ),
          PdfPageData(
            pageNumber: 2,
            heading: 'ЧАСТЬ 2 — КРИТИЧЕСКИЕ ОШИБКИ',
            body:
                'Никогда не ставьте задачу «сделать меня миллионером за час» или «научить Джерри играть в гольф». Это вызывает каскадное размножение Мисиксов.',
          ),
        ],
      ),
    ]);

    leaderboard.addAll([
      const LeaderboardEntry(
        id: 'lb_1',
        name: 'Злой Морти',
        dimension: 'Золотой сектор',
        badge: 'Кит мультивселенной',
        pnlPercent: 184.6,
        portfolioRc: 14200,
        authorEarnedRc: 3150,
        publishedCount: 4,
        accentColor: RickColors.mortyYellow,
      ),
      const LeaderboardEntry(
        id: 'lb_2',
        name: 'Рик C-137',
        dimension: 'C-137',
        badge: 'Создатель курса',
        pnlPercent: 142.3,
        portfolioRc: 9850,
        authorEarnedRc: 8920,
        publishedCount: 11,
        accentColor: RickColors.portalGreen,
      ),
      const LeaderboardEntry(
        id: 'lb_3',
        name: 'Птичья Личность',
        dimension: 'Мир Птиц',
        badge: 'Железные нервы',
        pnlPercent: 78.4,
        portfolioRc: 4300,
        authorEarnedRc: 2410,
        publishedCount: 5,
        accentColor: RickColors.rickCyan,
      ),
      const LeaderboardEntry(
        id: 'lb_4',
        name: 'Саммер Прайм',
        dimension: 'C-131',
        badge: 'Топ-автор PDF',
        pnlPercent: 52.1,
        portfolioRc: 2650,
        authorEarnedRc: 6780,
        publishedCount: 9,
        accentColor: RickColors.cosmicPurple,
      ),
      const LeaderboardEntry(
        id: 'lb_5',
        name: 'Мистер Жопосранчик',
        dimension: 'C-500A',
        badge: 'Свинг-трейдер',
        pnlPercent: 31.8,
        portfolioRc: 1520,
        authorEarnedRc: 1900,
        publishedCount: 3,
        accentColor: Color(0xFFFF8A65),
      ),
    ]);
  }
}
