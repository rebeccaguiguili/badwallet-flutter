class Wallet {
  final int id;
  final String phone;
  final String ownerName;
  final double balance;
  final String status;
  final String createdAt;

  Wallet({
    required this.id,
    required this.phone,
    required this.ownerName,
    required this.balance,
    required this.status,
    required this.createdAt,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      ownerName: json['ownerName'] ?? json['name'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'ownerName': ownerName,
        'balance': balance,
        'status': status,
        'createdAt': createdAt,
      };
}
