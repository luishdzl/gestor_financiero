import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';
import '../../models/transaction.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onViewAllTransactions;
  const DashboardScreen({super.key, this.onViewAllTransactions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Resumen'),
            actions: [
              Consumer<ThemeProvider>(
                builder: (context, tp, _) => IconButton(
                  icon: Icon(
                    tp.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  ),
                  onPressed: tp.toggleTheme,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Balance Total',
                          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.6))),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(provider.balance),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: provider.balance >= 0 ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
                          fontSize: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 360) {
                    return Row(
                      children: [
                        Expanded(
                          child: _SolidCard(
                            label: 'Ingresos',
                            amount: provider.totalIncome,
                            amountColor: const Color(0xFF00C48C),
                            format: currencyFormat,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SolidCard(
                            label: 'Gastos',
                            amount: provider.totalExpense,
                            amountColor: const Color(0xFFFF5C5C),
                            format: currencyFormat,
                          ),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _SolidCard(
                        label: 'Ingresos',
                        amount: provider.totalIncome,
                        amountColor: const Color(0xFF00C48C),
                        format: currencyFormat,
                      ),
                      const SizedBox(height: 12),
                      _SolidCard(
                        label: 'Gastos',
                        amount: provider.totalExpense,
                        amountColor: const Color(0xFFFF5C5C),
                        format: currencyFormat,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Text('Nueva Transacción', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              const _TransactionForm(),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Últimos Movimientos', style: theme.textTheme.titleLarge),
                  TextButton(
                    onPressed: onViewAllTransactions,
                    child: const Text('Ver todos'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: _RecentTransactions(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SolidCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color amountColor;
  final NumberFormat format;

  const _SolidCard({
    required this.label,
    required this.amount,
    required this.amountColor,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(format.format(amount),
                style: theme.textTheme.headlineMedium?.copyWith(color: amountColor, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _TransactionForm extends StatefulWidget {
  const _TransactionForm();

  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'income';
  int? _categoryId;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _currency = 'USD';
  String _date = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<AppProvider>();
    final categories = _type == 'income'
        ? provider.incomeCategories.map((c) => _DropdownItem(c.id!, c.name)).toList()
        : provider.expenseCategories.map((c) => _DropdownItem(c.id!, c.name)).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'income', label: Text('Ingreso')),
                  ButtonSegment(value: 'expense', label: Text('Gasto')),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() { _type = v.first; _categoryId = null; }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: ValueKey('cat_$_type'),
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Seleccione una categoría' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(labelText: 'Monto'),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Ingrese un monto';
                        final amt = double.tryParse(v);
                        if (amt == null || amt <= 0) return 'Monto inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: DropdownButtonFormField<String>(
                      initialValue: _currency,
                      decoration: const InputDecoration(labelText: 'Moneda'),
                      items: const [
                        DropdownMenuItem(value: 'USD', child: Text('USD')),
                        DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                        DropdownMenuItem(value: 'MXN', child: Text('MXN')),
                      ],
                      onChanged: (v) => setState(() => _currency = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Fecha'),
                controller: TextEditingController(text: _date),
                readOnly: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.parse(_date),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _date = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final amount = double.parse(_amountController.text);
                    await provider.addTransaction(Transaction(
                      type: _type,
                      amount: amount,
                      currency: _currency,
                      date: _date,
                      description: _descriptionController.text,
                      categoryId: _categoryId!,
                    ));
                    _amountController.clear();
                    _descriptionController.clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transacción agregada exitosamente'), backgroundColor: Color(0xFF00C48C)),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Agregar Transacción'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<AppProvider>();
    final transactions = provider.transactions.take(5).toList();

    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: theme.colorScheme.onSurface.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text('No hay transacciones', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: transactions.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final t = transactions[index];
        final dateFormat = DateFormat('dd/MM/yyyy');
        final date = DateTime.tryParse(t.date) ?? DateTime.now();
        final currencyFormat = NumberFormat.currency(
          symbol: t.currency == 'USD' ? '\$' : t.currency == 'EUR' ? '€' : 'MX\$',
          decimalDigits: 2,
        );

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.type == 'income'
                  ? const Color(0xFF00C48C).withValues(alpha: 0.12)
                  : const Color(0xFFFF5C5C).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              t.type == 'income' ? Icons.arrow_upward : Icons.arrow_downward,
              color: t.type == 'income' ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
              size: 20,
            ),
          ),
          title: Text(t.categoryName ?? '', style: theme.textTheme.labelLarge),
          subtitle: Text(dateFormat.format(date), style: theme.textTheme.bodyMedium),
          trailing: Text(
            '${t.type == 'income' ? '+' : '-'}${currencyFormat.format(t.amount)}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: t.type == 'income' ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
            ),
          ),
        );
      },
    );
  }
}

class _DropdownItem {
  final int id;
  final String name;
  _DropdownItem(this.id, this.name);
}
