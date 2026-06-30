class Facture {
  final String id;
  final String fournisseur;
  final double montant;
  final String reference;
  final String periode;
  bool isSelected;

  Facture({
    required this.id,
    required this.fournisseur,
    required this.montant,
    required this.reference,
    required this.periode,
    this.isSelected = false,
  });

  factory Facture.fromJson(Map<String, dynamic> json) {
    return Facture(
      id: json['id']?.toString() ?? '',
      fournisseur: json['fournisseur'] ?? json['provider'] ?? '',
      montant: (json['montant'] ?? json['amount'] ?? 0).toDouble(),
      reference: json['reference'] ?? '',
      periode: json['periode'] ?? json['period'] ?? '',
    );
  }
}
