import 'package:flutter/foundation.dart';

import '../data/local_market_repository.dart';
import '../domain/models/user_model.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final LocalMarketRepository _repository;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 350));

    final user = _repository.findUserByCredentials(email, password);
    _isLoading = false;

    if (user == null) {
      _errorMessage = 'Неверный email или пароль';
      notifyListeners();
      return false;
    }

    _currentUser = user;
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    if (_repository.findUserByEmail(email) != null) {
      _isLoading = false;
      _errorMessage = 'Пользователь с таким email уже существует';
      notifyListeners();
      return false;
    }

    _currentUser = _repository.registerUser(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> quickLogin(UserRole role) async {
    if (role == UserRole.admin) {
      await login(email: 'admin@nova.market', password: 'admin123');
    } else {
      await login(email: 'buyer@nova.market', password: 'password123');
    }
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}
