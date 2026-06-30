class Transaction {
  final int id;
  final String type;
  final double amount;
  final String description;
  final String date;
  final String senderPhone;
  final String receiverPhone;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    required this.senderPhone,
    required this.receiverPhone,
  });

  bool get isCredit =>
      type == 'DEPOSIT' || type == 'TRANSFER_IN' || type == 'RECEIVED';

  bool get isDebit =>
      type == 'WITHDRAW' || type == 'TRANSFER_OUT' || type == 'PAYMENT' || type == 'SENT';

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      description: json['description'] ?? '',
      date: json['date'] ?? json['createdAt'] ?? '',
      senderPhone: json['senderPhone'] ?? json['sender'] ?? '',
      receiverPhone: json['receiverPhone'] ?? json['receiver'] ?? '',
    );
  }
}
