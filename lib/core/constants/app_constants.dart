class AppConstants {
  // Sur émulateur Android, localhost = 10.0.2.2
  static const String baseUrl = 'http://10.0.2.2:8080';
  static const String apiWallets = '$baseUrl/api/wallets';
  static const String apiExternal = '$baseUrl/api/external';

  static const List<String> fournisseurs = [
    'WOYAFAL',
    'ISM',
    'RAPIDO',
    'SENELEC',
    'SDE',
    'EXPRESSO',
  ];
}
