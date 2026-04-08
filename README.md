# FinanceTracker - App Móvil de Gestión Financiera

Aplicación móvil Flutter para registrar ingresos y gastos, gestionar metas de ahorro y recibir consejos inteligentes del asistente IA.

## Características

### 💰 Registro de Ingresos y Gastos
- Registrá cualquier ingreso o gasto con descripción y monto
- **Clasificación automática por IA**: según la descripción, la app asigna automáticamente una categoría (Alimentación, Transporte, Vivienda, Entretenimiento, Salud, Educación, Compras, Servicios, Salario, Freelance, etc.)
- Historial completo con búsqueda y filtros por tipo

### 🎯 Metas de Ahorro
- Creá metas personalizadas (ej: "Comprar un reloj", "Vacaciones", "Laptop")
- Barra de progreso que muestra cuánto llevás ahorrado vs. el objetivo
- Distribución automática del ahorro mensual entre tus metas activas
- Opción de agregar ahorro manualmente a cada meta

### 🤖 Asistente Inteligente
- Analiza tus gastos mensuales por categoría
- **Alertas automáticas** cuando superás el porcentaje recomendado en una categoría (ej: Entretenimiento > 10% de ingresos)
- Consejos personalizados por categoría para reducir gastos
- Indicador de salud financiera mensual
- Recomendaciones de tasa de ahorro

### 📊 Dashboard
- Balance total
- Resumen mensual (ingresos, gastos, ahorro neto)
- Gráfico de torta de gastos por categoría
- Resumen de metas activas

## Estructura del Proyecto

```
lib/
├── main.dart                    # Punto de entrada
├── models/
│   ├── transaction.dart         # Modelo de transacción
│   ├── savings_goal.dart        # Modelo de meta de ahorro
│   ├── category_type.dart       # Enums y extensiones de categorías
│   └── advisor_alert.dart       # Modelo de alerta del asistente
├── providers/
│   ├── transaction_provider.dart  # Estado de transacciones
│   └── goals_provider.dart        # Estado de metas
├── services/
│   ├── category_service.dart    # Clasificador IA de categorías
│   ├── database_service.dart    # Persistencia SQLite
│   └── advisor_service.dart     # Análisis de gastos y alertas
├── screens/
│   ├── home_screen.dart         # Dashboard principal
│   ├── transactions_screen.dart # Lista de movimientos
│   ├── add_transaction_screen.dart # Agregar ingreso/gasto
│   ├── goals_screen.dart        # Metas de ahorro
│   ├── add_goal_screen.dart     # Crear meta
│   └── advisor_screen.dart      # Asistente IA
├── widgets/
│   ├── transaction_card.dart    # Tarjeta de transacción
│   ├── savings_goal_card.dart   # Tarjeta de meta con progress bar
│   └── spending_chart.dart      # Gráficos de gastos
└── theme/
    └── app_theme.dart           # Tema de la aplicación
```

## Tecnologías

- **Flutter** 3.x con Material Design 3
- **Provider** - Gestión de estado
- **sqflite** - Base de datos SQLite local
- **fl_chart** - Gráficos
- **intl** - Formateo de fechas y monedas

## Cómo ejecutar

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```
