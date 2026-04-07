import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String description;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  Color get categoryColor {
    if (type == TransactionType.income) {
      return Colors.green.shade400;
    }
    switch (category) {
      case 'Alimentación':
        return Colors.orange.shade400;
      case 'Transporte':
        return Colors.blue.shade400;
      case 'Vivienda':
        return Colors.brown.shade400;
      case 'Entretenimiento':
        return Colors.purple.shade400;
      case 'Salud':
        return Colors.red.shade400;
      case 'Educación':
        return Colors.indigo.shade400;
      case 'Compras':
        return Colors.pink.shade400;
      case 'Servicios':
        return Colors.teal.shade400;
      default:
        return Colors.grey.shade400;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'type': type.name,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => TransactionType.expense,
      ),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }

  Transaction copyWith({
    String? id,
    String? description,
    double? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
  }) {
    return Transaction(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }
}
