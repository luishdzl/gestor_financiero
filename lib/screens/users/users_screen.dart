import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/user.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _currencyController = TextEditingController();
  int? _editingId;

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  void _openModal({User? user}) {
    if (user != null) {
      _editingId = user.id;
      _nameController.text = user.name;
      _currencyController.text = user.defaultCurrency;
    } else {
      _editingId = null;
      _nameController.clear();
      _currencyController.text = 'USD';
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person_outline, color: Theme.of(context).colorScheme.primary, size: 24),
            const SizedBox(width: 8),
            Text(_editingId != null ? 'Editar Usuario' : 'Nuevo Usuario'),
          ],
        ),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _currencyController,
                decoration: const InputDecoration(labelText: 'Moneda', helperText: 'Código de 3 letras (ej: USD)'),
                maxLength: 3,
                textCapitalization: TextCapitalization.characters,
                validator: (v) {
                  if (v == null || v.trim().length != 3) return 'Debe ser código de 3 letras';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final provider = context.read<AppProvider>();
                final user = User(
                  id: _editingId,
                  name: _nameController.text.trim(),
                  defaultCurrency: _currencyController.text.trim().toUpperCase(),
                );
                if (_editingId != null) {
                  await provider.editUser(user);
                } else {
                  await provider.addUser(user);
                }
                _nameController.clear();
                _currencyController.text = 'USD';
                _editingId = null;
                if (context.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openModal(),
          ),
        ],
      ),
      body: provider.users.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 48, color: colorScheme.onSurface.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                  Text('No hay usuarios registrados', style: theme.textTheme.bodyMedium),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.users.length,
              itemBuilder: (context, index) {
                final user = provider.users[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    title: Text(user.name, style: theme.textTheme.labelLarge),
                    subtitle: Text('Moneda: ${user.defaultCurrency}', style: theme.textTheme.bodyMedium),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit_outlined, color: colorScheme.primary, size: 20),
                          onPressed: () => _openModal(user: user),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outlined, color: Color(0xFFFF5C5C), size: 20),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Eliminar usuario'),
                                content: Text('¿Eliminar a "${user.name}"?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
                                ],
                              ),
                            );
                            if (confirm == true) await provider.removeUser(user.id!);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
