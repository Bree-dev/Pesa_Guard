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

  factory InvestmentModel.fromJson(Map<String, dynamic> json) {
    return InvestmentModel(
      title: json['title'] ?? 'Investment Opportunity',
      whyText: json['whyText'] ?? 'Based on your financial profile.',
      actionText: json['actionText'] ?? 'View Details',
      expectedYield: json['expectedYield'] ?? 'Varies',
    );
  }
}
