import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/goals_provider.dart';
import '../models/transaction.dart';
import '../services/advisor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_card.dart';
import '../widgets/spending_chart.dart';
import 'add_transaction_screen.dart';
import 'transactions_screen.dart';
import 'goals_screen.dart';
import 'advisor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardPage(
        selectedMonth: _selectedMonth,
        onMonthChanged: (m) => setState(() => _selectedMonth = m),
        onGoToAdvisor: () => setState(() => _selectedIndex = 3),
      ),
      const TransactionsScreen(),
      const GoalsScreen(),
      const AdvisorScreen(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Movimientos',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Metas',
          ),
          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'Asistente',
          ),
        ],
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final VoidCallback onGoToAdvisor;

  const _DashboardPage({
    required this.selectedMonth,
    required this.onMonthChanged,
    required this.onGoToAdvisor,
  });

  @override
  Widget build(BuildContext context) {
    final txProvider = context.watch<TransactionProvider>();
    final goalsProvider = context.watch<GoalsProvider>();
    final now = DateTime.now();
    final year = selectedMonth.year;
    final month = selectedMonth.month;

    final income = txProvider.incomeForMonth(year, month);
    final expenses = txProvider.expensesForMonth(year, month);
    final savings = income - expenses;
    final balance = txProvider.balance;

    final alerts = AdvisorService.analyzeMonthly(
      txProvider.transactions,
      year,
      month,
    );

    final recentTx = txProvider.transactionsForMonth(year, month).take(5).toList();
    final expByCategory = txProvider.expensesByCategoryForMonth(year, month);

    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 FinanceTracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddTransactionScreen(),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<TransactionProvider>().loadTransactions();
          await context.read<GoalsProvider>().loadGoals();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Month selector
            _MonthSelector(
              selected: selectedMonth,
              onChanged: onMonthChanged,
            ),
            const SizedBox(height: 16),

            // Balance card
            _BalanceCard(balance: balance),
            const SizedBox(height: 16),

            // Income/Expense summary
            MonthlySummaryBar(income: income, expenses: expenses),
            const SizedBox(height: 8),

            // Savings this month
            if (savings > 0)
              Card(
                color: AppTheme.incomeColor.withOpacity(0.08),
                child: ListTile(
                  leading: const Text('💸', style: TextStyle(fontSize: 22)),
                  title: const Text(
                    'Ahorro del mes',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    '\$${savings.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppTheme.incomeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

            // Alerts banner
            if (alerts.isNotEmpty) ...[
              const SizedBox(height: 16),
              _AlertsBanner(count: alerts.length, onTap: onGoToAdvisor),
            ],

            // Goals summary
            if (goalsProvider.goals.isNotEmpty) ...[
              const SizedBox(height: 16),
              _GoalsSummary(goalsProvider: goalsProvider),
            ],

            // Spending chart
            if (expByCategory.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SectionTitle(title: 'Gastos por categoría'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SpendingPieChart(data: expByCategory),
                ),
              ),
            ],

            // Recent transactions
            if (recentTx.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SectionTitle(
                title: 'Últimos movimientos',
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text('Ver todos'),
                ),
              ),
              ...recentTx.map((t) => TransactionCard(transaction: t)),
            ],

            if (txProvider.transactions.isEmpty)
              const _EmptyState(),

            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddTransactionScreen(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo movimiento'),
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
          onPressed: () => onChanged(
            DateTime(selected.year, selected.month - 1),
          ),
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
              : () => onChanged(
                    DateTime(selected.year, selected.month + 1),
                  ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  const _BalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: balance >= 0
              ? [AppTheme.primaryColor, const Color(0xFF42A5F5)]
              : [AppTheme.expenseColor, Colors.red.shade300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (balance >= 0 ? AppTheme.primaryColor : AppTheme.expenseColor)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Balance Total',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _AlertsBanner({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Row(
          children: [
            const Text('⚠️', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tienes $count alerta${count > 1 ? 's' : ''} de gastos excedidos este mes',
                style: TextStyle(
                  color: Colors.amber.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.amber.shade700),
          ],
        ),
      ),
    );
  }
}

class _GoalsSummary extends StatelessWidget {
  final GoalsProvider goalsProvider;
  const _GoalsSummary({required this.goalsProvider});

  @override
  Widget build(BuildContext context) {
    final active = goalsProvider.goals.where((g) => !g.isCompleted).toList();
    if (active.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Mis metas de ahorro'),
        ...active.take(2).map((g) => Card(
              margin:
                  const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
              child: ListTile(
                leading: const Text('🎯', style: TextStyle(fontSize: 22)),
                title: Text(g.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: g.progress,
                      backgroundColor: Colors.grey.shade200,
                      color: AppTheme.primaryColor,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${(g.progress * 100).toStringAsFixed(1)}% - \$${g.currentAmount.toStringAsFixed(0)} / \$${g.targetAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Text('💳', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          const Text(
            'Sin movimientos registrados',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tocá el botón + para agregar\ntu primer ingreso o gasto',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
