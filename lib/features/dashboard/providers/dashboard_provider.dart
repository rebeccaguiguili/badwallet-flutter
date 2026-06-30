import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../../../models/transaction.dart';

enum DashboardState { initial, loading, loaded, error }

class DashboardProvider extends ChangeNotifier {
  final ApiService _api;

  DashboardProvider(this._api);

  DashboardState _state = DashboardState.initial;
  double _balance = 0;
  List<Transaction> _recentTransactions = [];
  String _errorMessage = '';
  bool _balanceVisible = true;

  DashboardState get state => _state;
  double get balance => _balance;
  List<Transaction> get recentTransactions => _recentTransactions.take(5).toList();
  String get errorMessage => _errorMessage;
  bool get balanceVisible => _balanceVisible;

  void toggleBalanceVisibility() {
    _balanceVisible = !_balanceVisible;
    notifyListeners();
  }

  Future<void> loadDashboard(String phone) async {
    _state = DashboardState.loading;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getBalance(phone),
        _api.getTransactions(phone),
      ]);
      _balance = results[0] as double;
      _recentTransactions = results[1] as List<Transaction>;
      _state = DashboardState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = DashboardState.error;
    }
    notifyListeners();
  }

  Future<void> refreshBalance(String phone) async {
    try {
      _balance = await _api.getBalance(phone);
      notifyListeners();
    } catch (_) {}
  }
}
