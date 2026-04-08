import 'package:flutter_test/flutter_test.dart';
import 'package:finance_tracker/services/category_service.dart';
import 'package:finance_tracker/models/transaction.dart';

void main() {
  group('CategoryService - Clasificación de gastos', () {
    test('Clasifica "almuerzo en restaurante" como Alimentación', () {
      final result = CategoryService.classifyExpense('almuerzo en restaurante');
      expect(result, 'Alimentación');
    });

    test('Clasifica "taxi al aeropuerto" como Transporte', () {
      final result = CategoryService.classifyExpense('taxi al aeropuerto');
      expect(result, 'Transporte');
    });

    test('Clasifica "pago de alquiler" como Vivienda', () {
      final result = CategoryService.classifyExpense('pago de alquiler mensual');
      expect(result, 'Vivienda');
    });

    test('Clasifica "entradas al cine" como Entretenimiento', () {
      final result = CategoryService.classifyExpense('entradas al cine');
      expect(result, 'Entretenimiento');
    });

    test('Clasifica "consulta médica" como Salud', () {
      final result = CategoryService.classifyExpense('consulta médica con el doctor');
      expect(result, 'Salud');
    });

    test('Clasifica "curso de programación" como Educación', () {
      final result = CategoryService.classifyExpense('curso de programación en udemy');
      expect(result, 'Educación');
    });

    test('Clasifica "compra de ropa" como Compras', () {
      final result = CategoryService.classifyExpense('compra de ropa y zapatos');
      expect(result, 'Compras');
    });

    test('Clasifica "factura de electricidad" como Servicios', () {
      final result = CategoryService.classifyExpense('factura de electricidad');
      expect(result, 'Servicios');
    });

    test('Clasifica descripción desconocida como Otros', () {
      final result = CategoryService.classifyExpense('xyzabc123');
      expect(result, 'Otros');
    });
  });

  group('CategoryService - Clasificación de ingresos', () {
    test('Clasifica "cobro de sueldo" como Salario', () {
      final result = CategoryService.classifyIncome('cobro de sueldo mensual');
      expect(result, 'Salario');
    });

    test('Clasifica "pago por proyecto freelance" como Freelance', () {
      final result = CategoryService.classifyIncome('pago por proyecto freelance');
      expect(result, 'Freelance');
    });

    test('Clasifica "dividendos de inversión" como Inversión', () {
      final result = CategoryService.classifyIncome('dividendos de inversión');
      expect(result, 'Inversión');
    });

    test('Clasifica "regalo de cumpleaños" como Regalo', () {
      final result = CategoryService.classifyIncome('regalo de cumpleaños');
      expect(result, 'Regalo');
    });
  });

  group('CategoryService - Método unificado classify()', () {
    test('Classify gasto: devuelve categoría de gasto', () {
      final result =
          CategoryService.classify(TransactionType.expense, 'pizza para cenar');
      expect(result, 'Alimentación');
    });

    test('Classify ingreso: devuelve categoría de ingreso', () {
      final result =
          CategoryService.classify(TransactionType.income, 'cobro de sueldo');
      expect(result, 'Salario');
    });
  });

  group('CategoryService - Listas de categorías', () {
    test('expenseCategories no está vacía', () {
      expect(CategoryService.expenseCategories, isNotEmpty);
    });

    test('incomeCategories no está vacía', () {
      expect(CategoryService.incomeCategories, isNotEmpty);
    });

    test('expenseCategories contiene "Alimentación"', () {
      expect(CategoryService.expenseCategories, contains('Alimentación'));
    });

    test('incomeCategories contiene "Salario"', () {
      expect(CategoryService.incomeCategories, contains('Salario'));
    });
  });
}
