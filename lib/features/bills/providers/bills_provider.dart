import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';
import '../../../models/facture.dart';

enum BillsState { initial, loading, loaded, paying, error }

class BillsProvider extends ChangeNotifier {
  final ApiService _api;

  BillsProvider(this._api);

  BillsState _state = BillsState.initial;
  List<Facture> _factures = [];
  String _errorMessage = '';
  String _selectedFournisseur = 'WOYAFAL';

  BillsState get state => _state;
  List<Facture> get factures => _factures;
  String get errorMessage => _errorMessage;
  String get selectedFournisseur => _selectedFournisseur;

  List<Facture> get selectedFactures =>
      _factures.where((f) => f.isSelected).toList();

  double get totalSelected =>
      selectedFactures.fold(0, (sum, f) => sum + f.montant);

  void selectFournisseur(String fournisseur) {
    _selectedFournisseur = fournisseur;
    notifyListeners();
    loadFactures(fournisseur);
  }

  void toggleFacture(Facture facture) {
    facture.isSelected = !facture.isSelected;
    notifyListeners();
  }

  void toggleAll(bool value) {
    for (final f in _factures) {
      f.isSelected = value;
    }
    notifyListeners();
  }

  Future<void> loadFactures(String fournisseur) async {
    _state = BillsState.loading;
    _factures = [];
    notifyListeners();
    try {
      _factures = await _api.getFactures(fournisseur);
      _state = BillsState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _state = BillsState.error;
    }
    notifyListeners();
  }

  Future<bool> paySelected(String phone) async {
    if (selectedFactures.isEmpty) return false;
    _state = BillsState.paying;
    notifyListeners();
    try {
      await _api.payFactures(
        phone: phone,
        factureIds: selectedFactures.map((f) => f.id).toList(),
      );
      _factures.removeWhere((f) => f.isSelected);
      _state = BillsState.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _state = BillsState.error;
      notifyListeners();
      return false;
    }
  }
}
