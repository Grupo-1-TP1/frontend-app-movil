import '../models/transaction.dart';
import '../models/category_type.dart';
import '../models/advisor_alert.dart';

/// Servicio que analiza los gastos mensuales y genera alertas y consejos
/// cuando el gasto en una categoría supera el porcentaje recomendado.
class AdvisorService {
  /// Genera alertas para el mes y año indicados.
  static List<AdvisorAlert> analyzeMonthly(
    List<Transaction> transactions,
    int year,
    int month,
  ) {
    final monthly = transactions.where((t) {
      return t.date.year == year && t.date.month == month;
    }).toList();

    final totalIncome = monthly
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (sum, t) => sum + t.amount);

    if (totalIncome <= 0) return [];

    // Acumula gastos por categoría
    final Map<String, double> spentByCategory = {};
    for (final t in monthly.where((t) => t.type == TransactionType.expense)) {
      spentByCategory[t.category] =
          (spentByCategory[t.category] ?? 0) + t.amount;
    }

    final alerts = <AdvisorAlert>[];

    for (final expCat in ExpenseCategory.values) {
      final label = expCat.label;
      final spent = spentByCategory[label] ?? 0.0;
      if (spent <= 0) continue;

      final percent = spent / totalIncome;
      final maxPercent = expCat.recommendedMaxPercent;

      if (percent > maxPercent) {
        alerts.add(AdvisorAlert(
          category: label,
          spentAmount: spent,
          incomeAmount: totalIncome,
          spentPercent: percent,
          maxRecommendedPercent: maxPercent,
          message: _buildMessage(label, percent, maxPercent),
          advice: _buildAdvice(expCat, percent, maxPercent),
        ));
      }
    }

    // Ordena: las más críticas primero
    alerts.sort((a, b) => b.spentPercent.compareTo(a.spentPercent));

    return alerts;
  }

  static String _buildMessage(
    String category,
    double percent,
    double maxPercent,
  ) {
    final p = (percent * 100).toStringAsFixed(1);
    final max = (maxPercent * 100).toStringAsFixed(0);
    return '⚠️ Gastaste el $p% de tus ingresos en $category. '
        'El máximo recomendado es $max%.';
  }

  static String _buildAdvice(
    ExpenseCategory category,
    double percent,
    double maxPercent,
  ) {
    final excess = ((percent - maxPercent) * 100).toStringAsFixed(1);

    switch (category) {
      case ExpenseCategory.food:
        return 'Considera cocinar más en casa y planificar tus comidas '
            'semanalmente. Puedes reducir en $excess% para alcanzar tu meta '
            'de ahorro.';
      case ExpenseCategory.transport:
        return 'Evalúa usar transporte público más frecuentemente o '
            'compartir viajes. Reducir en $excess% te ayudará a ahorrar más.';
      case ExpenseCategory.housing:
        return 'Tus gastos de vivienda son altos. Revisa si hay servicios '
            'que puedas ajustar. Intenta reducir en $excess%.';
      case ExpenseCategory.entertainment:
        return 'El ocio es importante, pero excediste el límite sugerido. '
            'Busca actividades gratuitas o económicas y reduce en $excess% '
            'para proteger tu ahorro.';
      case ExpenseCategory.health:
        return 'La salud es prioridad, pero si es posible compara precios '
            'en farmacias y revisa coberturas de obra social. '
            'Excediste en $excess%.';
      case ExpenseCategory.education:
        return 'Invertir en educación es valioso. Si es posible, busca '
            'becas, descuentos o recursos gratuitos para reducir en $excess%.';
      case ExpenseCategory.shopping:
        return 'Considera hacer una lista antes de comprar y evitar '
            'compras impulsivas. Podrías reducir en $excess% este mes.';
      case ExpenseCategory.utilities:
        return 'Revisa el consumo de servicios en tu hogar. Pequeños '
            'hábitos como apagar luces pueden ayudarte a reducir en $excess%.';
      case ExpenseCategory.other:
        return 'Llevá un registro detallado de estos gastos para '
            'identificar cuáles son prescindibles. Excediste en $excess%.';
    }
  }

  /// Calcula el ahorro neto del mes indicado.
  static double monthlyNetSavings(
    List<Transaction> transactions,
    int year,
    int month,
  ) {
    final monthly = transactions.where((t) {
      return t.date.year == year && t.date.month == month;
    });

    final income = monthly
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (s, t) => s + t.amount);

    final expense = monthly
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (s, t) => s + t.amount);

    return income - expense;
  }
}
