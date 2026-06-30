import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../../models/wallet.dart';
import '../../models/transaction.dart';
import '../../models/facture.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<double> getBalance(String phone) async {
    final response = await _client.get(
      Uri.parse('${AppConstants.apiWallets}/$phone/balance'),
      headers: _headers,
    );
    _handleError(response);
    return (jsonDecode(response.body) as num).toDouble();
  }

  Future<Wallet> getWalletByPhone(String phone) async {
    final response = await _client.get(
      Uri.parse('${AppConstants.apiWallets}/$phone'),
      headers: _headers,
    );
    _handleError(response);
    return Wallet.fromJson(jsonDecode(response.body));
  }

  Future<List<Transaction>> getTransactions(String phone) async {
    final response = await _client.get(
      Uri.parse('${AppConstants.apiWallets}/$phone/transactions'),
      headers: _headers,
    );
    _handleError(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => Transaction.fromJson(e)).toList();
  }

  Future<void> transfer({
    required String senderPhone,
    required String receiverPhone,
    required double amount,
    String? description,
  }) async {
    final response = await _client.post(
      Uri.parse('${AppConstants.apiWallets}/transfer'),
      headers: _headers,
      body: jsonEncode({
        'senderPhone': senderPhone,
        'receiverPhone': receiverPhone,
        'amount': amount,
        'description': description ?? 'Transfert BadWallet',
      }),
    );
    _handleError(response);
  }

  Future<List<Facture>> getFactures(String fournisseur) async {
    final response = await _client.get(
      Uri.parse('${AppConstants.apiExternal}/factures/$fournisseur'),
      headers: _headers,
    );
    _handleError(response);
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => Facture.fromJson(e)).toList();
  }

  Future<void> payFactures({
    required String phone,
    required List<String> factureIds,
  }) async {
    final response = await _client.post(
      Uri.parse('${AppConstants.apiWallets}/pay-factures'),
      headers: _headers,
      body: jsonEncode({
        'phone': phone,
        'factureIds': factureIds,
      }),
    );
    _handleError(response);
  }

  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      String message = 'Une erreur est survenue';
      try {
        final body = jsonDecode(response.body);
        message = body['message'] ?? body['error'] ?? message;
      } catch (_) {}
      throw ApiException(message, response.statusCode);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}
