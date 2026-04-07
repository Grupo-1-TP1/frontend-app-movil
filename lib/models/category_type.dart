// Categorías de gastos
enum ExpenseCategory {
  food,
  transport,
  housing,
  entertainment,
  health,
  education,
  shopping,
  utilities,
  other,
}

// Categorías de ingresos
enum IncomeCategory {
  salary,
  freelance,
  investment,
  gift,
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Alimentación';
      case ExpenseCategory.transport:
        return 'Transporte';
      case ExpenseCategory.housing:
        return 'Vivienda';
      case ExpenseCategory.entertainment:
        return 'Entretenimiento';
      case ExpenseCategory.health:
        return 'Salud';
      case ExpenseCategory.education:
        return 'Educación';
      case ExpenseCategory.shopping:
        return 'Compras';
      case ExpenseCategory.utilities:
        return 'Servicios';
      case ExpenseCategory.other:
        return 'Otros';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategory.food:
        return '🍽️';
      case ExpenseCategory.transport:
        return '🚌';
      case ExpenseCategory.housing:
        return '🏠';
      case ExpenseCategory.entertainment:
        return '🎉';
      case ExpenseCategory.health:
        return '💊';
      case ExpenseCategory.education:
        return '📚';
      case ExpenseCategory.shopping:
        return '🛍️';
      case ExpenseCategory.utilities:
        return '💡';
      case ExpenseCategory.other:
        return '📦';
    }
  }

  // Porcentaje máximo recomendado del ingreso mensual
  double get recommendedMaxPercent {
    switch (this) {
      case ExpenseCategory.food:
        return 0.30;
      case ExpenseCategory.transport:
        return 0.15;
      case ExpenseCategory.housing:
        return 0.35;
      case ExpenseCategory.entertainment:
        return 0.10;
      case ExpenseCategory.health:
        return 0.10;
      case ExpenseCategory.education:
        return 0.10;
      case ExpenseCategory.shopping:
        return 0.10;
      case ExpenseCategory.utilities:
        return 0.10;
      case ExpenseCategory.other:
        return 0.05;
    }
  }
}

extension IncomeCategoryExtension on IncomeCategory {
  String get label {
    switch (this) {
      case IncomeCategory.salary:
        return 'Salario';
      case IncomeCategory.freelance:
        return 'Freelance';
      case IncomeCategory.investment:
        return 'Inversión';
      case IncomeCategory.gift:
        return 'Regalo';
      case IncomeCategory.other:
        return 'Otros';
    }
  }

  String get emoji {
    switch (this) {
      case IncomeCategory.salary:
        return '💼';
      case IncomeCategory.freelance:
        return '💻';
      case IncomeCategory.investment:
        return '📈';
      case IncomeCategory.gift:
        return '🎁';
      case IncomeCategory.other:
        return '💰';
    }
  }
}
