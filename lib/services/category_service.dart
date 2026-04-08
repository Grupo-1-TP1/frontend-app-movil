import '../models/category_type.dart';
import '../models/transaction.dart';

/// Servicio de clasificación de categorías mediante análisis de palabras clave.
/// Simula una IA que asigna categorías automáticamente según la descripción.
class CategoryService {
  // Palabras clave para categorías de GASTOS
  static const Map<ExpenseCategory, List<String>> _expenseKeywords = {
    ExpenseCategory.food: [
      'comida', 'almuerzo', 'cena', 'desayuno', 'merienda', 'restaurant',
      'restaurante', 'café', 'cafetería', 'pizza', 'hamburguesa', 'sushi',
      'delivery', 'pedido', 'panadería', 'supermercado', 'mercado', 'feria',
      'verdulería', 'carnicería', 'snack', 'bebida', 'helado', 'postre',
      'comedor', 'bar de comida', 'food', 'empanadas', 'facturas', 'alfajor',
    ],
    ExpenseCategory.transport: [
      'taxi', 'uber', 'cabify', 'remis', 'colectivo', 'micro', 'bus',
      'subte', 'metro', 'tren', 'bondi', 'nafta', 'gasolina', 'combustible',
      'estacionamiento', 'parking', 'peaje', 'viaje', 'transporte',
      'bicicleta', 'moto', 'auto', 'vehiculo', 'vehículo', 'sube',
      'boleto', 'pasaje', 'vuelo', 'aeropuerto', 'avion', 'avión',
    ],
    ExpenseCategory.housing: [
      'alquiler', 'arriendo', 'hipoteca', 'expensas', 'mantenimiento',
      'plomero', 'electricista', 'pintura', 'reparación', 'reparacion',
      'vivienda', 'hogar', 'casa', 'departamento', 'depto', 'inmobiliaria',
      'muebles', 'deco', 'decoración', 'cortinas', 'colchon', 'cama',
    ],
    ExpenseCategory.entertainment: [
      'cine', 'teatro', 'concierto', 'show', 'fiesta', 'club', 'boliche',
      'bar', 'disco', 'ocio', 'entretenimiento', 'juego', 'videojuego',
      'netflix', 'spotify', 'streaming', 'suscripción', 'suscripcion',
      'salida', 'turismo', 'viaje', 'vacaciones', 'hotel', 'paseo',
      'deporte', 'gym', 'gimnasio', 'futbol', 'fútbol', 'cancha',
    ],
    ExpenseCategory.health: [
      'doctor', 'médico', 'medico', 'farmacia', 'medicamento', 'medicina',
      'hospital', 'clínica', 'clinica', 'consulta', 'turno', 'análisis',
      'analisis', 'laboratorio', 'psicólogo', 'psicologo', 'dentista',
      'odontología', 'fisioterapeuta', 'kinesiólogo', 'oftalmólogo',
      'salud', 'obra social', 'prepaga', 'seguro médico',
    ],
    ExpenseCategory.education: [
      'universidad', 'facultad', 'colegio', 'escuela', 'curso', 'clase',
      'libro', 'material', 'cuota', 'matrícula', 'matricula', 'estudio',
      'educación', 'educacion', 'capacitación', 'capacitacion', 'taller',
      'seminario', 'diplomado', 'master', 'maestría', 'posgrado', 'udemy',
      'coursera', 'platzi', 'tutorial',
    ],
    ExpenseCategory.shopping: [
      'ropa', 'zapatos', 'zapatillas', 'indumentaria', 'shopping',
      'compras', 'tienda', 'outlet', 'mercadolibre', 'amazon', 'falabella',
      'electrodoméstico', 'electronico', 'electrónico', 'celular', 'tablet',
      'computadora', 'laptop', 'accesorio', 'bolso', 'cartera', 'mochila',
      'regalo', 'cumpleaños', 'navidad',
    ],
    ExpenseCategory.utilities: [
      'electricidad', 'luz', 'agua', 'gas', 'internet', 'wifi', 'teléfono',
      'telefono', 'celular', 'factura', 'servicio', 'cable', 'telefonía',
      'telefonia', 'prepago', 'recarga', 'impuesto', 'abono', 'cuota',
    ],
  };

  // Palabras clave para categorías de INGRESOS
  static const Map<IncomeCategory, List<String>> _incomeKeywords = {
    IncomeCategory.salary: [
      'sueldo', 'salario', 'pago', 'cobro', 'haberes', 'jornal',
      'quincena', 'mensual', 'trabajo', 'empresa', 'jefe', 'patrón',
      'patron', 'empleador', 'nomina', 'nómina', 'ingreso', 'acreditación',
      'acreditacion',
    ],
    IncomeCategory.freelance: [
      'freelance', 'proyecto', 'cliente', 'factura', 'honorarios',
      'consultoria', 'consultoría', 'servicio', 'diseño', 'desarrollo',
      'programación', 'programacion', 'marketing', 'redacción', 'redaccion',
      'fotografía', 'fotografia', 'contrato',
    ],
    IncomeCategory.investment: [
      'inversión', 'inversion', 'dividendo', 'interés', 'interes',
      'ganancia', 'bolsa', 'acciones', 'cripto', 'bitcoin', 'plazo fijo',
      'renta', 'alquiler', 'rentabilidad', 'fondo', 'bono', 'acción',
    ],
    IncomeCategory.gift: [
      'regalo', 'cumpleaños', 'navidad', 'propina', 'tip', 'donación',
      'donacion', 'herencia', 'prestamo', 'préstamo', 'devolucion',
      'devolución', 'reembolso',
    ],
  };

  /// Clasifica un gasto según la descripción dada.
  static String classifyExpense(String description) {
    final lower = description.toLowerCase();
    int maxMatches = 0;
    ExpenseCategory bestCategory = ExpenseCategory.other;

    for (final entry in _expenseKeywords.entries) {
      int matches = 0;
      for (final keyword in entry.value) {
        if (lower.contains(keyword)) {
          matches++;
        }
      }
      if (matches > maxMatches) {
        maxMatches = matches;
        bestCategory = entry.key;
      }
    }

    return bestCategory.label;
  }

  /// Clasifica un ingreso según la descripción dada.
  static String classifyIncome(String description) {
    final lower = description.toLowerCase();
    int maxMatches = 0;
    IncomeCategory bestCategory = IncomeCategory.other;

    for (final entry in _incomeKeywords.entries) {
      int matches = 0;
      for (final keyword in entry.value) {
        if (lower.contains(keyword)) {
          matches++;
        }
      }
      if (matches > maxMatches) {
        maxMatches = matches;
        bestCategory = entry.key;
      }
    }

    return bestCategory.label;
  }

  /// Clasifica una transacción según el tipo y la descripción.
  static String classify(TransactionType type, String description) {
    if (type == TransactionType.income) {
      return classifyIncome(description);
    } else {
      return classifyExpense(description);
    }
  }

  /// Retorna todas las categorías de gasto disponibles.
  static List<String> get expenseCategories =>
      ExpenseCategory.values.map((c) => c.label).toList();

  /// Retorna todas las categorías de ingreso disponibles.
  static List<String> get incomeCategories =>
      IncomeCategory.values.map((c) => c.label).toList();
}
