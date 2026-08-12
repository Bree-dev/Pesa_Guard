class TransactionModel {
  final String id;
  final String title;
  final String time;
  final double amount;
  final String accountType; // 'M-Pesa' or 'Bank'
  final bool isDeposit;
  final double? realExtractedBalance; // 👈 NEW: Stores the actual balance reported in the SMS

  TransactionModel({
    required this.id,
    required this.title,
    required this.time,
    required this.amount,
    required this.accountType,
    required this.isDeposit,
    this.realExtractedBalance,
  });

  // Convert a data row to a standard map format for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'time': time,
      'amount': amount,
      'accountType': accountType,
      'isDeposit': isDeposit,
      'realExtractedBalance': realExtractedBalance,
    };
  }

  // Restore a database record back into a clean Flutter object
  factory TransactionModel.fromMap(Map<dynamic, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      time: map['time'] as String,
      amount: (map['amount'] as num).toDouble(),
      accountType: map['accountType'] as String,
      isDeposit: map['isDeposit'] as bool,
      realExtractedBalance: map['realExtractedBalance'] != null 
          ? (map['realExtractedBalance'] as num).toDouble() 
          : null,
    );
  }
}
