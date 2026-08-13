class TransactionModel {
  final String id;
  final String title;
  final String time; // Stores ISO 8601 string or time description
  final double amount;
  final String accountType; // 'M-Pesa' or 'Bank'
  final bool isDeposit;
  final double? realExtractedBalance; // Stores actual balance extracted from SMS

  TransactionModel({
    required this.id,
    required this.title,
    required this.time,
    required this.amount,
    required this.accountType,
    required this.isDeposit,
    this.realExtractedBalance,
  });

  /// Helper to convert ISO time string to DateTime object dynamically
  DateTime get parsedTime {
    return DateTime.tryParse(time) ?? DateTime.now();
  }

  /// Convert a data row to a standard map format for storage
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

  /// Alias for JSON serialization
  Map<String, dynamic> toJson() => toMap();

  /// Restore a database record back into a clean Flutter object with fallback safeguards
  factory TransactionModel.fromMap(Map<dynamic, dynamic> map) {
    return TransactionModel(
      id: (map['id'] as String?) ?? 'TX_${DateTime.now().millisecondsSinceEpoch}',
      title: (map['title'] as String?) ?? 'Unknown Transaction',
      time: (map['time'] as String?) ?? DateTime.now().toIso8601String(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      accountType: (map['accountType'] as String?) ?? 'M-Pesa',
      isDeposit: (map['isDeposit'] as bool?) ?? false,
      realExtractedBalance: map['realExtractedBalance'] != null
          ? (map['realExtractedBalance'] as num).toDouble()
          : null,
    );
  }

  /// Alias for JSON deserialization
  factory TransactionModel.fromJson(Map<dynamic, dynamic> json) =>
      TransactionModel.fromMap(json);

  /// Helper method for creating updated immutable copies
  TransactionModel copyWith({
    String? id,
    String? title,
    String? time,
    double? amount,
    String? accountType,
    bool? isDeposit,
    double? realExtractedBalance,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      amount: amount ?? this.amount,
      accountType: accountType ?? this.accountType,
      isDeposit: isDeposit ?? this.isDeposit,
      realExtractedBalance: realExtractedBalance ?? this.realExtractedBalance,
    );
  }
}