import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goals_provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/savings_goal_card.dart';
import '../theme/app_theme.dart';
import 'add_goal_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goalsProvider = context.watch<GoalsProvider>();
    final txProvider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metas de ahorro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddGoalScreen()),
            ),
          ),
        ],
      ),
      body: goalsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : goalsProvider.goals.isEmpty
              ? _EmptyGoals(
                  onAdd: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddGoalScreen()),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 12, bottom: 100),
                  children: [
                    // Summary card
                    _GoalsSummaryCard(goalsProvider: goalsProvider),
                    const SizedBox(height: 8),

                    // Distribute savings button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _DistributeSavingsButton(
                        txProvider: txProvider,
                        goalsProvider: goalsProvider,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Goal cards
                    ...goalsProvider.goals.map(
                      (g) => SavingsGoalCard(
                        goal: g,
                        onAddSavings: () => _showAddSavingsDialog(
                          context,
                          g.id,
                          g.name,
                        ),
                        onDelete: () => _confirmDelete(context, g.id, g.name),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddGoalScreen()),
        ),
        icon: const Icon(Icons.flag),
        label: const Text('Nueva meta'),
      ),
    );
  }

  void _showAddSavingsDialog(
      BuildContext context, String goalId, String name) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Agregar ahorro a "$name"'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Monto',
            prefixText: '\$ ',
          ),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount =
                  double.tryParse(controller.text.replaceAll(',', '.'));
              if (amount != null && amount > 0) {
                context
                    .read<GoalsProvider>()
                    .addSavingsToGoal(goalId, amount);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('✅ \$${amount.toStringAsFixed(2)} agregado'),
                    backgroundColor: AppTheme.incomeColor,
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar meta'),
        content: Text('¿Deseas eliminar la meta "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<GoalsProvider>().deleteGoal(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _GoalsSummaryCard extends StatelessWidget {
  final GoalsProvider goalsProvider;
  const _GoalsSummaryCard({required this.goalsProvider});

  @override
  Widget build(BuildContext context) {
    final total = goalsProvider.goals.length;
    final completed = goalsProvider.goals.where((g) => g.isCompleted).length;
    final totalTarget = goalsProvider.goals
        .fold<double>(0, (s, g) => s + g.targetAmount);
    final totalSaved = goalsProvider.goals
        .fold<double>(0, (s, g) => s + g.currentAmount);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: AppTheme.primaryColor.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Stat(label: 'Total metas', value: '$total'),
            _Stat(label: 'Completadas', value: '$completed'),
            _Stat(
              label: 'Ahorro total',
              value: '\$${totalSaved.toStringAsFixed(0)}',
            ),
            _Stat(
              label: 'Objetivo',
              value: '\$${totalTarget.toStringAsFixed(0)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _DistributeSavingsButton extends StatelessWidget {
  final TransactionProvider txProvider;
  final GoalsProvider goalsProvider;

  const _DistributeSavingsButton({
    required this.txProvider,
    required this.goalsProvider,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final savings =
        txProvider.savingsForMonth(now.year, now.month);

    if (savings <= 0) return const SizedBox.shrink();

    return OutlinedButton.icon(
      onPressed: () async {
        await goalsProvider.distributeMonthlySavings(savings);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ \$${savings.toStringAsFixed(2)} distribuidos entre tus metas',
              ),
              backgroundColor: AppTheme.incomeColor,
            ),
          );
        }
      },
      icon: const Icon(Icons.auto_awesome),
      label: Text(
        'Distribuir ahorro del mes (\$${savings.toStringAsFixed(2)})',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryColor,
        side: const BorderSide(color: AppTheme.primaryColor),
      ),
    );
  }
}

class _EmptyGoals extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyGoals({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎯', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            const Text(
              'Sin metas de ahorro',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Crea tu primera meta para empezar a\nahorrar hacia tus objetivos',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Crear meta'),
            ),
          ],
        ),
      ),
    );
  }
}
