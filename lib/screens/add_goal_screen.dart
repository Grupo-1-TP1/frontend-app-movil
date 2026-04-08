import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/goals_provider.dart';
import '../theme/app_theme.dart';

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime? _deadline;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final amount = double.tryParse(
          _amountController.text.replaceAll(',', '.'),
        ) ??
        0;

    try {
      await context.read<GoalsProvider>().addGoal(
            name: _nameController.text.trim(),
            description: _descController.text.trim(),
            targetAmount: amount,
            deadline: _deadline,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎯 Meta creada con éxito'),
            backgroundColor: AppTheme.incomeColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva meta de ahorro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel(text: 'Nombre de la meta'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Ej: Comprar un reloj, Vacaciones, Laptop...',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                maxLength: 60,
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Ingresá un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              const _FieldLabel(text: 'Descripción (opcional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  hintText: 'Detalla tu objetivo...',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                maxLines: 2,
                maxLength: 200,
              ),
              const SizedBox(height: 16),

              const _FieldLabel(text: 'Monto objetivo'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: '\$ ',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Ingresá un monto objetivo';
                  }
                  final val =
                      double.tryParse(v.replaceAll(',', '.'));
                  if (val == null || val <= 0) {
                    return 'Ingresá un monto válido mayor a 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const _FieldLabel(text: 'Fecha límite (opcional)'),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDeadline,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppTheme.primaryColor),
                      const SizedBox(width: 12),
                      Text(
                        _deadline == null
                            ? 'Sin fecha límite'
                            : '${_deadline!.day.toString().padLeft(2, '0')}/'
                                '${_deadline!.month.toString().padLeft(2, '0')}/'
                                '${_deadline!.year}',
                        style: TextStyle(
                          fontSize: 16,
                          color: _deadline == null
                              ? Colors.grey.shade400
                              : Colors.black,
                        ),
                      ),
                      const Spacer(),
                      if (_deadline != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () =>
                              setState(() => _deadline = null),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          color: Colors.grey.shade400,
                        )
                      else
                        Icon(
                          Icons.edit_calendar_outlined,
                          color: Colors.grey.shade400,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Preview card
              if (_nameController.text.isNotEmpty ||
                  _amountController.text.isNotEmpty)
                _GoalPreview(
                  name: _nameController.text.isEmpty
                      ? 'Mi meta'
                      : _nameController.text,
                  amount: double.tryParse(
                        _amountController.text.replaceAll(',', '.'),
                      ) ??
                      0,
                ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.flag),
                  label: Text(
                    _isSaving ? 'Creando...' : 'Crear meta',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }
}

class _GoalPreview extends StatelessWidget {
  final String name;
  final double amount;

  const _GoalPreview({required this.name, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.primaryColor.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.preview_outlined,
                    size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 4),
                const Text(
                  'Vista previa',
                  style: TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            if (amount > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: 0.0,
                backgroundColor: Colors.grey.shade200,
                color: AppTheme.primaryColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 4),
              Text(
                '\$0 / \$${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
