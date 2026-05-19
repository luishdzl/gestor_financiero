import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/expense_group.dart';
import '../../models/expense_category.dart';

class ExpenseCategoriesScreen extends StatefulWidget {
  const ExpenseCategoriesScreen({super.key});

  @override
  State<ExpenseCategoriesScreen> createState() => _ExpenseCategoriesScreenState();
}

class _ExpenseCategoriesScreenState extends State<ExpenseCategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Gastos'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          indicatorColor: theme.colorScheme.primary,
          tabs: const [
            Tab(text: 'Categorías'),
            Tab(text: 'Grupos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CategoriesTab(onSwitchTab: () => _tabController.animateTo(1)),
          const _GroupsTab(),
        ],
      ),
    );
  }
}

class _CategoriesTab extends StatefulWidget {
  final VoidCallback onSwitchTab;
  const _CategoriesTab({required this.onSwitchTab});

  @override
  State<_CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<_CategoriesTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int? _editingId;
  int? _selectedGroupId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    setState(() { _editingId = null; _selectedGroupId = null; });
  }

  void _editCategory(ExpenseCategory cat) {
    _nameController.text = cat.name;
    setState(() { _editingId = cat.id; _selectedGroupId = cat.groupId; });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    final cat = ExpenseCategory(
      id: _editingId,
      name: _nameController.text.trim(),
      groupId: _selectedGroupId,
    );
    if (_editingId != null) {
      await provider.editExpenseCategory(cat);
    } else {
      await provider.addExpenseCategory(cat);
    }
    _resetForm();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<AppProvider>();
    final categories = provider.expenseCategories;
    final groups = provider.expenseGroups;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'El nombre es requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedGroupId,
                      decoration: const InputDecoration(labelText: 'Grupo (opcional)'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Sin grupo')),
                        ...groups.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))),
                      ],
                      onChanged: (v) => setState(() => _selectedGroupId = v),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            child: Text(_editingId != null ? 'Actualizar' : 'Agregar'),
                          ),
                        ),
                        if (_editingId != null) ...[
                          const SizedBox(width: 12),
                          TextButton(onPressed: _resetForm, child: const Text('Cancelar')),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: categories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.category_outlined, size: 48, color: colorScheme.onSurface.withValues(alpha: 0.2)),
                        Text('No hay categorías registradas', style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        TextButton(onPressed: widget.onSwitchTab, child: const Text('Crear grupo primero')),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: categories.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final group = groups.where((g) => g.id == cat.groupId).firstOrNull;
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          title: Text(cat.name, style: theme.textTheme.labelLarge),
                          subtitle: group != null
                              ? Text('Grupo: ${group.name}', style: theme.textTheme.bodyMedium)
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_outlined, color: colorScheme.primary, size: 20),
                                onPressed: () => _editCategory(cat),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outlined, color: Color(0xFFFF5C5C), size: 20),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Confirmar eliminación'),
                                      content: Text('¿Eliminar "${cat.name}"?\n¡Esta acción es irreversible!'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) await provider.removeExpenseCategory(cat.id!);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _GroupsTab extends StatefulWidget {
  const _GroupsTab();

  @override
  State<_GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<_GroupsTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int? _editingId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    setState(() => _editingId = null);
  }

  void _editGroup(ExpenseGroup g) {
    _nameController.text = g.name;
    setState(() => _editingId = g.id);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    final group = ExpenseGroup(id: _editingId, name: _nameController.text.trim());
    if (_editingId != null) {
      await provider.editExpenseGroup(group);
    } else {
      await provider.addExpenseGroup(group);
    }
    _resetForm();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<AppProvider>();
    final groups = provider.expenseGroups;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Nombre del grupo', isDense: true),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(_editingId != null ? 'Actualizar' : 'Agregar'),
                    ),
                    if (_editingId != null) ...[
                      const SizedBox(width: 8),
                      TextButton(onPressed: _resetForm, child: const Text('Cancelar')),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: groups.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.group_outlined, size: 48, color: colorScheme.onSurface.withValues(alpha: 0.2)),
                        const SizedBox(height: 12),
                        Text('No hay grupos registrados', style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final g = groups[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          title: Text(g.name, style: theme.textTheme.labelLarge),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_outlined, color: colorScheme.primary, size: 20),
                                onPressed: () => _editGroup(g),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outlined, color: Color(0xFFFF5C5C), size: 20),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Confirmar eliminación'),
                                      content: Text('¿Eliminar grupo "${g.name}"?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) await provider.removeExpenseGroup(g.id!);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
