import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _phoneKey = 'user_phone';

  String? _phone;
  bool _isLoading = false;

  String? get phone => _phone;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _phone != null && _phone!.isNotEmpty;

  Future<void> loadSavedPhone() async {
    _phone = await _storage.read(key: _phoneKey);
    notifyListeners();
  }

  Future<void> login(String phone) async {
    _isLoading = true;
    notifyListeners();
    await _storage.write(key: _phoneKey, value: phone);
    _phone = phone;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _storage.delete(key: _phoneKey);
    _phone = null;
    notifyListeners();
  }
}
