import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../../../models/transaction.dart';

enum HistoryState { initial, loading, loaded, error }

class HistoryProvider extends ChangeNotifier {
  final ApiService _api;

  HistoryProvider(this._api);

  HistoryState _state = HistoryState.initial;
  List<Transaction> _all = [];
  List<Transaction> _filtered = [];
  String _errorMessage = '';
  String _filterType = 'Tous';

  HistoryState get state => _state;
  List<Transaction> get transactions => _filtered;
  String get errorMessage => _errorMessage;
  String get filterType => _filterType;

  static const List<String> filterTypes = ['Tous', 'Dépôts', 'Retraits', 'Transferts'];

  Future<void> loadHistory(String phone) async {
    _state = HistoryState.loading;
    notifyListeners();
    try {
      _all = await _api.getTransactions(phone);
      _applyFilter();
      _state = HistoryState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = HistoryState.error;
    }
    notifyListeners();
  }

  void setFilter(String type) {
    _filterType = type;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    switch (_filterType) {
      case 'Dépôts':
        _filtered = _all.where((t) => t.isCredit).toList();
        break;
      case 'Retraits':
        _filtered = _all
            .where((t) => t.type == 'WITHDRAW' || t.type == 'PAYMENT')
            .toList();
        break;
      case 'Transferts':
        _filtered = _all
            .where((t) => t.type.contains('TRANSFER'))
            .toList();
        break;
      default:
        _filtered = List.from(_all);
    }
  }
}
