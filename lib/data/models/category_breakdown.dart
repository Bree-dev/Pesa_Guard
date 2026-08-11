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
}
