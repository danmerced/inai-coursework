import 'package:flutter/material.dart';

import '../domain/models/cart_item_model.dart';
import '../domain/models/order_model.dart';
import '../domain/models/product_model.dart';
import '../domain/models/user_model.dart';

class LocalMarketRepository {
  LocalMarketRepository() {
    _seedData();
  }

  final List<AppUser> _users = [];
  final List<Product> _products = [];
  final List<MarketOrder> _orders = [];

  List<AppUser> get users => List.unmodifiable(_users);
  List<Product> get products => List.unmodifiable(_products);
  List<MarketOrder> get orders => List.unmodifiable(_orders);

  void _seedData() {
    _users.addAll([
      const AppUser(
        id: 'u_buyer_1',
        name: 'Алексей Смирнов',
        email: 'buyer@nova.market',
        password: 'password123',
        role: UserRole.buyer,
        phone: '+996 555 123 456',
        defaultAddress: 'г. Бишкек, пр. Чуй, 155, кв. 42',
      ),
      const AppUser(
        id: 'u_admin_1',
        name: 'Мария Волкова',
        email: 'admin@nova.market',
        password: 'admin123',
        role: UserRole.admin,
        phone: '+996 700 999 001',
        defaultAddress: 'Склад NovaMarket, ул. Ибраимова, 103',
      ),
    ]);

    _products.addAll([
      const Product(
        id: 'p_1',
        title: 'Механическая клавиатура KeyPro 75',
        brand: 'NovaTech',
        description: 'Компактная беспроводная клавиатура формата 75% с горячей заменой свитчей, алюминиевым корпусом и мягкой RGB-подсветкой.',
        price: 8990,
        oldPrice: 10990,
        category: ProductCategory.electronics,
        stock: 9,
        rating: 4.9,
        reviewsCount: 128,
        iconOverride: Icons.keyboard_rounded,
        isFeatured: true,
        specs: {
          'Подключение': 'Bluetooth 5.3 / 2.4 ГГц / USB-C',
          'Переключатели': 'Tactile Brown (Hot-Swap)',
          'Аккумулятор': '4000 мАч (до 120 ч)',
        },
      ),
      const Product(
        id: 'p_2',
        title: 'Наушники Pulse ANC Studio',
        brand: 'AcousticLab',
        description: 'Полноразмерные наушники с адаптивным шумоподавлением до 45 дБ, режимом прозрачности и поддержкой LDAC.',
        price: 14490,
        oldPrice: 17990,
        category: ProductCategory.audio,
        stock: 3,
        rating: 4.8,
        reviewsCount: 94,
        iconOverride: Icons.headphones_rounded,
        isFeatured: true,
        specs: {
          'Шумоподавление': 'Гибридное ANC 45 дБ',
          'Автономность': 'До 55 часов',
          'Вес': '248 г',
        },
      ),
      const Product(
        id: 'p_3',
        title: 'Смарт-часы Chrono Fit S4',
        brand: 'NovaTech',
        description: 'AMOLED-дисплей 1.43", встроенный GPS, мониторинг сна и пульса, влагозащита 5 ATM и 14 дней без подзарядки.',
        price: 11200,
        category: ProductCategory.electronics,
        stock: 14,
        rating: 4.7,
        reviewsCount: 61,
        iconOverride: Icons.watch_rounded,
        specs: {
          'Экран': '1.43" AMOLED 60 Гц',
          'Защита': '5 ATM / Сапфировое стекло',
          'Навигация': 'Двухдиапазонный GPS',
        },
      ),
      const Product(
        id: 'p_4',
        title: 'Худи Oversize Minimalist',
        brand: 'NordWear',
        description: 'Плотный футер 420 г/м² из 100% органического хлопка. Свободный крой, мягкий внутренний начёс и усиленные манжеты.',
        price: 4590,
        oldPrice: 5490,
        category: ProductCategory.clothing,
        stock: 18,
        rating: 4.9,
        reviewsCount: 215,
        iconOverride: Icons.checkroom_rounded,
        isFeatured: true,
        specs: {
          'Состав': '100% органический хлопок',
          'Плотность': '420 г/м²',
          'Посадка': 'Oversize Unisex',
        },
      ),
      const Product(
        id: 'p_5',
        title: 'Умная настольная лампа Lumina Bar',
        brand: 'HomeGrid',
        description: 'Регулировка цветовой температуры 2700K–6500K, индекс цветопередачи Ra 97, сенсорное управление и беспроводная зарядка в базе.',
        price: 3890,
        category: ProductCategory.home,
        stock: 2,
        rating: 4.8,
        reviewsCount: 47,
        iconOverride: Icons.light_rounded,
        specs: {
          'Световой поток': '900 Лм (Ra 97)',
          'Питание': 'USB-C PD 20W',
          'Зарядка Qi': '15 Вт в основании',
        },
      ),
      const Product(
        id: 'p_6',
        title: 'Портативная колонка Wave Mini',
        brand: 'AcousticLab',
        description: 'Компактная акустика с пассивным излучателем басов, защитой IP67 и возможностью объединения в стереопару.',
        price: 5290,
        oldPrice: 6190,
        category: ProductCategory.audio,
        stock: 11,
        rating: 4.6,
        reviewsCount: 83,
        iconOverride: Icons.speaker_rounded,
        specs: {
          'Мощность': '20 Вт RMS',
          'Защита': 'IP67 (вода и пыль)',
          'Автономность': 'До 18 часов',
        },
      ),
      const Product(
        id: 'p_7',
        title: 'Коврик для йоги и фитнеса ProGrip',
        brand: 'AeroSport',
        description: 'Профессиональный коврик толщиной 6 мм из экологичного TPE с антискользящим покрытием и ремнём для переноски.',
        price: 2790,
        category: ProductCategory.sport,
        stock: 7,
        rating: 4.8,
        reviewsCount: 52,
        iconOverride: Icons.self_improvement_rounded,
        specs: {
          'Размер': '183 × 66 см',
          'Толщина': '6 мм',
          'Материал': 'Эко-TPE без запаха',
        },
      ),
      const Product(
        id: 'p_8',
        title: 'Чистая архитектура. Искусство разработки',
        brand: 'DevPress',
        description: 'Классическое руководство по проектированию масштабируемых программных систем, принципам SOLID и разделению слоёв.',
        price: 1890,
        category: ProductCategory.books,
        stock: 0,
        rating: 5.0,
        reviewsCount: 310,
        iconOverride: Icons.auto_stories_rounded,
        specs: {
          'Переплёт': 'Твёрдый',
          'Страниц': '352 стр.',
          'Издание': 'Обновлённое',
        },
      ),
    ]);

    _orders.addAll([
      MarketOrder(
        id: 'NM-1042',
        userId: 'u_buyer_1',
        customerName: 'Алексей Смирнов',
        items: [
          CartItem(product: _products[0], quantity: 1),
          CartItem(product: _products[4], quantity: 1),
        ],
        subtotal: 12880,
        discount: 1288,
        total: 11592,
        deliveryAddress: 'г. Бишкек, пр. Чуй, 155, кв. 42',
        paymentMethod: 'Картой онлайн',
        status: OrderStatus.shipping,
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        promoCode: 'NOVA10',
      ),
      MarketOrder(
        id: 'NM-1039',
        userId: 'u_buyer_1',
        customerName: 'Алексей Смирнов',
        items: [CartItem(product: _products[3], quantity: 2)],
        subtotal: 9180,
        discount: 0,
        total: 9180,
        deliveryAddress: 'г. Бишкек, пр. Чуй, 155, кв. 42',
        paymentMethod: 'При получении',
        status: OrderStatus.delivered,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ]);
  }

  // --- Auth ---
  AppUser? findUserByCredentials(String email, String password) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized && user.password == password) {
        return user;
      }
    }
    return null;
  }

  AppUser? findUserByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized) return user;
    }
    return null;
  }

  AppUser registerUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    final user = AppUser(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      role: role,
    );
    _users.add(user);
    return user;
  }

  // --- Products CRUD ---
  void addProduct(Product product) {
    _products.insert(0, product);
  }

  void updateProduct(Product updated) {
    final idx = _products.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _products[idx] = updated;
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
  }

  void decrementStock(String productId, int qty) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      final current = _products[idx];
      final nextStock = (current.stock - qty).clamp(0, 9999);
      _products[idx] = current.copyWith(stock: nextStock);
    }
  }

  // --- Orders ---
  void addOrder(MarketOrder order) {
    _orders.insert(0, order);
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _orders[idx] = _orders[idx].copyWith(status: status);
    }
  }
}
