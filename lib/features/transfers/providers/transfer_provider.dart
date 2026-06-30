import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';

enum TransferState { initial, loading, success, error }

class TransferProvider extends ChangeNotifier {
  final ApiService _api;

  TransferProvider(this._api);

  TransferState _state = TransferState.initial;
  String _errorMessage = '';

  TransferState get state => _state;
  String get errorMessage => _errorMessage;

  Future<bool> transfer({
    required String senderPhone,
    required String receiverPhone,
    required double amount,
    String? description,
  }) async {
    _state = TransferState.loading;
    notifyListeners();
    try {
      await _api.transfer(
        senderPhone: senderPhone,
        receiverPhone: receiverPhone,
        amount: amount,
        description: description,
      );
      _state = TransferState.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = TransferState.error;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _state = TransferState.initial;
    _errorMessage = '';
    notifyListeners();
  }
}
