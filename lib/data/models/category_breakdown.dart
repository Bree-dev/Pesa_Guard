import 'package:flutter/material.dart';

class CategoryBreakdown {
  final String categoryName;
  final double amount;
  final Color displayColor;
  final IconData icon;

  CategoryBreakdown({
    required this.categoryName,
    required this.amount,
    required this.displayColor,
    required this.icon,
  });

  /// Calculates the dynamic percentage of total spending for chart rendering
  double percentageOfTotal(double totalSpend) {
    if (totalSpend <= 0) return 0.0;
    return (amount / totalSpend) * 100;
  }

  /// Converts category object to Map for local persistence
  Map<String, dynamic> toMap() {
    return {
      'categoryName': categoryName,
      'amount': amount,
      'displayColor': displayColor.value, // Store ARGB int value
      'icon': icon.codePoint, // Store IconData codePoint
    };
  }

  /// Alias for JSON serialization
  Map<String, dynamic> toJson() => toMap();

  /// Restores category object safely from local storage
  factory CategoryBreakdown.fromMap(Map<dynamic, dynamic> map) {
    return CategoryBreakdown(
      categoryName: (map['categoryName'] as String?) ?? 'General',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      displayColor: map['displayColor'] != null
          ? Color(map['displayColor'] as int)
          : Colors.blue,
      icon: map['icon'] != null
          ? IconData(map['icon'] as int, fontFamily: 'MaterialIcons')
          : Icons.category,
    );
  }

  /// Alias for JSON deserialization
  factory CategoryBreakdown.fromJson(Map<dynamic, dynamic> json) =>
      CategoryBreakdown.fromMap(json);
}