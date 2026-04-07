import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onDelete;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final formatter = NumberFormat.currency(locale: 'es_AR', symbol: '\$');
    final dateFormatter = DateFormat('dd/MM/yyyy', 'es');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.categoryColor.withOpacity(0.15),
          child: Text(
            _categoryEmoji(transaction.category, isIncome),
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          transaction.description,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: transaction.categoryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                transaction.category,
                style: TextStyle(
                  fontSize: 11,
                  color: transaction.categoryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              dateFormatter.format(transaction.date),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isIncome ? '+' : '-'}${formatter.format(transaction.amount)}',
              style: TextStyle(
                color: isIncome
                    ? AppTheme.incomeColor
                    : AppTheme.expenseColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: Colors.grey.shade400,
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _categoryEmoji(String category, bool isIncome) {
    if (isIncome) {
      switch (category) {
        case 'Salario':
          return '💼';
        case 'Freelance':
          return '💻';
        case 'Inversión':
          return '📈';
        case 'Regalo':
          return '🎁';
        default:
          return '💰';
      }
    }
    switch (category) {
      case 'Alimentación':
        return '🍽️';
      case 'Transporte':
        return '🚌';
      case 'Vivienda':
        return '🏠';
      case 'Entretenimiento':
        return '🎉';
      case 'Salud':
        return '💊';
      case 'Educación':
        return '📚';
      case 'Compras':
        return '🛍️';
      case 'Servicios':
        return '💡';
      default:
        return '📦';
    }
  }
}
