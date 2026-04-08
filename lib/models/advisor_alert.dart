class AdvisorAlert {
  final String category;
  final double spentAmount;
  final double incomeAmount;
  final double spentPercent;
  final double maxRecommendedPercent;
  final String message;
  final String advice;

  const AdvisorAlert({
    required this.category,
    required this.spentAmount,
    required this.incomeAmount,
    required this.spentPercent,
    required this.maxRecommendedPercent,
    required this.message,
    required this.advice,
  });

  bool get isCritical => spentPercent >= maxRecommendedPercent * 1.5;
}
