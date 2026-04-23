import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _currentUser;
  final DatabaseService _dbService = DatabaseService();

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    final user = await _dbService.getUser(email, password);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signup(String name, String email, String password) async {
    try {
      final user = {
        'id': const Uuid().v4(),
        'name': name,
        'email': email,
        'password': password,
      };
      await _dbService.insertUser(user);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
