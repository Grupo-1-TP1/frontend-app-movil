import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../services/advisor_service.dart';
import '../models/advisor_alert.dart';
import '../theme/app_theme.dart';

class AdvisorScreen extends StatefulWidget {
  const AdvisorScreen({super.key});

  @override
  State<AdvisorScreen> createState() => _AdvisorScreenState();
}

class _AdvisorScreenState extends State<AdvisorScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;

    final alerts = AdvisorService.analyzeMonthly(
      txProvider.transactions,
      year,
      month,
    );

    final income = txProvider.incomeForMonth(year, month);
    final expenses = txProvider.expensesForMonth(year, month);
    final savings = income - expenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🤖 Asistente IA'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Month selector
          _MonthSelector(
            selected: _selectedMonth,
            onChanged: (m) => setState(() => _selectedMonth = m),
          ),
          const SizedBox(height: 16),

          // Financial health card
          _FinancialHealthCard(
            income: income,
            expenses: expenses,
            savings: savings,
            alertsCount: alerts.length,
          ),
          const SizedBox(height: 16),

          if (alerts.isEmpty)
            _NoAlertsCard(hasData: income > 0)
          else ...[
            Row(
              children: [
                const Text('⚠️', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  '${alerts.length} alerta${alerts.length > 1 ? 's' : ''} este mes',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...alerts.map((a) => _AlertCard(alert: a, income: income)),
          ],

          const SizedBox(height: 16),
          // Tips section
          if (income > 0) _SavingsTipsCard(savings: savings, income: income),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;

  const _MonthSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMMM yyyy', 'es');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () =>
              onChanged(DateTime(selected.year, selected.month - 1)),
        ),
        Text(
          formatter.format(selected).toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: selected.year == DateTime.now().year &&
                  selected.month == DateTime.now().month
              ? null
              : () =>
                  onChanged(DateTime(selected.year, selected.month + 1)),
        ),
      ],
    );
  }
}

class _FinancialHealthCard extends StatelessWidget {
  final double income;
  final double expenses;
  final double savings;
  final int alertsCount;

  const _FinancialHealthCard({
    required this.income,
    required this.expenses,
    required this.savings,
    required this.alertsCount,
  });

  String get _healthEmoji {
    if (income <= 0) return '📊';
    if (alertsCount == 0 && savings > 0) return '🟢';
    if (alertsCount <= 2 && savings >= 0) return '🟡';
    return '🔴';
  }

  String get _healthLabel {
    if (income <= 0) return 'Sin datos';
    if (alertsCount == 0 && savings > 0) return 'Excelente';
    if (alertsCount <= 2 && savings >= 0) return 'Precaución';
    return 'Alerta';
  }

  Color get _healthColor {
    if (income <= 0) return Colors.grey;
    if (alertsCount == 0 && savings > 0) return AppTheme.incomeColor;
    if (alertsCount <= 2 && savings >= 0) return Colors.amber.shade700;
    return AppTheme.expenseColor;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_healthEmoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Salud financiera del mes',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      _healthLabel,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _healthColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniStat(
                  label: 'Ingresos',
                  value: '\$${income.toStringAsFixed(0)}',
                  color: AppTheme.incomeColor,
                ),
                _MiniStat(
                  label: 'Gastos',
                  value: '\$${expenses.toStringAsFixed(0)}',
                  color: AppTheme.expenseColor,
                ),
                _MiniStat(
                  label: 'Ahorro neto',
                  value: '\$${savings.toStringAsFixed(0)}',
                  color: savings >= 0 ? AppTheme.incomeColor : AppTheme.expenseColor,
                ),
                _MiniStat(
                  label: 'Alertas',
                  value: '$alertsCount',
                  color: alertsCount == 0 ? AppTheme.incomeColor : Colors.amber.shade700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class _AlertCard extends StatefulWidget {
  final AdvisorAlert alert;
  final double income;

  const _AlertCard({required this.alert, required this.income});

  @override
  State<_AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<_AlertCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.alert;
    final pctSpent = (a.spentPercent * 100).toStringAsFixed(1);
    final pctMax = (a.maxRecommendedPercent * 100).toStringAsFixed(0);
    final barColor =
        a.isCritical ? AppTheme.expenseColor : Colors.amber.shade700;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: barColor.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    a.isCritical
                        ? Icons.dangerous_outlined
                        : Icons.warning_amber_outlined,
                    color: barColor,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.category,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '$pctSpent% de tus ingresos (máx. $pctMax%)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: a.maxRecommendedPercent
                          .clamp(0.0, 1.0),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: a.spentPercent.clamp(0.0, 1.0),
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${a.spentAmount.toStringAsFixed(2)} gastado',
                    style: TextStyle(
                      fontSize: 12,
                      color: barColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Límite: \$${(widget.income * a.maxRecommendedPercent).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),

              // Expanded advice
              if (_expanded) ...[
                const Divider(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        a.advice,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NoAlertsCard extends StatelessWidget {
  final bool hasData;
  const _NoAlertsCard({required this.hasData});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.incomeColor.withOpacity(0.07),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              hasData ? '🎉' : '📊',
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 8),
            Text(
              hasData
                  ? '¡Tus finanzas están bajo control!'
                  : 'Sin datos para analizar',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              hasData
                  ? 'No superaste los límites recomendados en ninguna categoría este mes. ¡Excelente trabajo!'
                  : 'Registra ingresos y gastos para ver el análisis del asistente.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingsTipsCard extends StatelessWidget {
  final double savings;
  final double income;

  const _SavingsTipsCard({
    required this.savings,
    required this.income,
  });

  @override
  Widget build(BuildContext context) {
    final savingsPct = (savings / income * 100).toStringAsFixed(1);

    String tip;
    String emoji;
    if (savings < 0) {
      tip =
          'Este mes gastaste más de lo que ingresaste. Revisá tus gastos e intentá reducir en las categorías más altas.';
      emoji = '🔴';
    } else if (savings / income < 0.10) {
      tip =
          'Tu tasa de ahorro es baja ($savingsPct%). Se recomienda ahorrar al menos el 20% de tus ingresos.';
      emoji = '🟡';
    } else if (savings / income < 0.20) {
      tip =
          'Vas bien con un ahorro de $savingsPct%, pero podés mejorar. Intentá llegar al 20%.';
      emoji = '🟡';
    } else {
      tip =
          '¡Excelente! Estás ahorrando el $savingsPct% de tus ingresos. Seguí así y alcanzarás tus metas más rápido.';
      emoji = '🟢';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                const Text(
                  'Consejo del asistente',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
