class InvestmentModel {
  final String title;
  final String whyText;
  final String actionText;
  final String expectedYield;

  InvestmentModel({
    required this.title,
    required this.whyText,
    required this.actionText,
    required this.expectedYield,
  });

  /// Factory constructor to parse JSON with strict String type-casting guards
  factory InvestmentModel.fromJson(Map<dynamic, dynamic> json) {
    return InvestmentModel(
      title: json['title']?.toString() ?? 'Investment Opportunity',
      whyText: json['whyText']?.toString() ?? 'Based on your financial profile.',
      actionText: json['actionText']?.toString() ?? 'View Details',
      expectedYield: json['expectedYield']?.toString() ?? 'Competitive Return',
    );
  }

  /// Alias for Map-based deserialization from Hive
  factory InvestmentModel.fromMap(Map<dynamic, dynamic> map) =>
      InvestmentModel.fromJson(map);

  /// Converts the model to a Map for Hive persistence or JSON encoding
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'whyText': whyText,
      'actionText': actionText,
      'expectedYield': expectedYield,
    };
  }

  /// Alias for JSON serialization
  Map<String, dynamic> toJson() => toMap();
}