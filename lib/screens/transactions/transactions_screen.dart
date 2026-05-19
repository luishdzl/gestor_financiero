import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';
import '../../models/transaction.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Transacciones')),
      body: Column(
        children: [
          _Filters(provider: provider),
          Expanded(child: _TransactionListTable(provider: provider)),
          _Pagination(provider: provider),
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  final AppProvider provider;
  const _Filters({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtrar por tipo', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: '', label: Text('Todos')),
                ButtonSegment(value: 'income', label: Text('Ingresos')),
                ButtonSegment(value: 'expense', label: Text('Gastos')),
              ],
              selected: {provider.filterType},
              onSelectionChanged: (v) => provider.setFilterType(v.first),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 400) {
                  return Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(context, true),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Desde', isDense: true),
                            child: Text(provider.filterStartDate.isEmpty ? '' : provider.filterStartDate,
                                style: theme.textTheme.bodyMedium),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(context, false),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Hasta', isDense: true),
                            child: Text(provider.filterEndDate.isEmpty ? '' : provider.filterEndDate,
                                style: theme.textTheme.bodyMedium),
                          ),
                        ),
                      ),
                      if (provider.filterStartDate.isNotEmpty || provider.filterEndDate.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            provider.setFilterStartDate('');
                            provider.setFilterEndDate('');
                          },
                        ),
                    ],
                  );
                }
                return Column(
                  children: [
                    InkWell(
                      onTap: () => _pickDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Desde', isDense: true),
                        child: Text(provider.filterStartDate.isEmpty ? '' : provider.filterStartDate,
                            style: theme.textTheme.bodyMedium),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _pickDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Hasta', isDense: true),
                        child: Text(provider.filterEndDate.isEmpty ? '' : provider.filterEndDate,
                            style: theme.textTheme.bodyMedium),
                      ),
                    ),
                    if (provider.filterStartDate.isNotEmpty || provider.filterEndDate.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            provider.setFilterStartDate('');
                            provider.setFilterEndDate('');
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pickDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final formatted = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      if (isStart) {
        provider.setFilterStartDate(formatted);
      } else {
        provider.setFilterEndDate(formatted);
      }
    }
  }
}

class _TransactionListTable extends StatelessWidget {
  final AppProvider provider;
  const _TransactionListTable({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: colorScheme.onSurface.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text('No hay transacciones', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    final dateFormat = DateFormat('dd/MM/yyyy');

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: provider.transactions.length,
      itemBuilder: (context, index) {
        final t = provider.transactions[index];
        final date = DateTime.tryParse(t.date) ?? DateTime.now();
        final currencyFormat = NumberFormat.currency(
          symbol: t.currency == 'USD' ? '\$' : t.currency == 'EUR' ? '€' : 'MX\$',
          decimalDigits: 2,
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            title: Row(
              children: [
                Flexible(
                  child: Text(t.categoryName ?? '', style: theme.textTheme.labelLarge, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: t.type == 'income'
                        ? const Color(0xFF00C48C).withValues(alpha: 0.12)
                        : const Color(0xFFFF5C5C).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    t.type == 'income' ? 'Ingreso' : 'Gasto',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: t.type == 'income' ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Text('${dateFormat.format(date)}  •  ${t.description ?? ''}',
                style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${t.type == 'income' ? '+' : '-'}${currencyFormat.format(t.amount)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: t.type == 'income' ? const Color(0xFF00C48C) : const Color(0xFFFF5C5C),
                  ),
                ),
                const SizedBox(width: 4),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: colorScheme.onSurface.withValues(alpha: 0.4), size: 20),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      _showEditDialog(context, t);
                    } else if (value == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Eliminar transacción'),
                          content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
                          ],
                        ),
                      );
                      if (confirm == true) await provider.removeTransaction(t.id!);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                    const PopupMenuItem(value: 'delete', child: Text('Eliminar', style: TextStyle(color: Color(0xFFFF5C5C)))),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, Transaction transaction) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: _EditTransactionDialog(transaction: transaction),
      ),
    );
  }
}

class _EditTransactionDialog extends StatefulWidget {
  final Transaction transaction;
  const _EditTransactionDialog({required this.transaction});

  @override
  State<_EditTransactionDialog> createState() => _EditTransactionDialogState();
}

class _EditTransactionDialogState extends State<_EditTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  late int _categoryId;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late String _currency;
  late String _date;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _type = t.type;
    _categoryId = t.categoryId;
    _currency = t.currency;
    _date = t.date;
    _amountController = TextEditingController(text: t.amount.toStringAsFixed(2));
    _descriptionController = TextEditingController(text: t.description ?? '');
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
        ? provider.incomeCategories.map((c) => _DropdownItem2(c.id!, c.name)).toList()
        : provider.expenseCategories.map((c) => _DropdownItem2(c.id!, c.name)).toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.edit_outlined, color: colorScheme.primary, size: 24),
                const SizedBox(width: 8),
                Text('Editar Transacción', style: theme.textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 20),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'income', label: Text('Ingreso')),
                ButtonSegment(value: 'expense', label: Text('Gasto')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() { _type = v.first; _categoryId = categories.first.id; }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              key: ValueKey('cat_edit_$_type'),
              initialValue: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => _categoryId = v!,
              validator: (v) => v == null ? 'Seleccione categoría' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Monto'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Requerido';
                final amt = double.tryParse(v);
                if (amt == null || amt <= 0) return 'Inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(labelText: 'Moneda'),
              items: const [
                DropdownMenuItem(value: 'USD', child: Text('USD')),
                DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                DropdownMenuItem(value: 'MXN', child: Text('MXN')),
              ],
              onChanged: (v) => _currency = v!,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() {
                    _date = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  });
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Fecha'),
                child: Text(_date, style: theme.textTheme.bodyLarge),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final updated = widget.transaction.copyWith(
                      type: _type,
                      amount: double.parse(_amountController.text),
                      currency: _currency,
                      date: _date,
                      description: _descriptionController.text,
                      categoryId: _categoryId,
                    );
                    await provider.editTransaction(updated);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Guardar Cambios'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  final AppProvider provider;
  const _Pagination({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerTheme.color ?? const Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: provider.currentPage > 1 ? () => provider.setPage(provider.currentPage - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('Página ${provider.currentPage} de ${provider.totalPages > 0 ? provider.totalPages : 1}',
                style: theme.textTheme.bodyMedium),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: provider.currentPage < provider.totalPages ? () => provider.setPage(provider.currentPage + 1) : null,
          ),
          const SizedBox(width: 16),
          DropdownButton<int>(
            value: provider.limit,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 5, child: Text('5')),
              DropdownMenuItem(value: 10, child: Text('10')),
              DropdownMenuItem(value: 25, child: Text('25')),
              DropdownMenuItem(value: 50, child: Text('50')),
            ],
            onChanged: (v) => provider.setLimit(v!),
          ),
        ],
      ),
    );
  }
}

class _DropdownItem2 {
  final int id;
  final String name;
  _DropdownItem2(this.id, this.name);
}
