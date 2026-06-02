import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/backup_service.dart';
import '../../providers/app_provider.dart';
import '../../models/user.dart';
import '../apoyanos/apoyanos_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _backupService = BackupService.instance;
  bool _exporting = false;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      await _backupService.exportDatabase();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Base de datos exportada'), backgroundColor: Color(0xFF00C48C)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar: $e'), backgroundColor: const Color(0xFFFF5C5C)),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    try {
      await _backupService.importDatabase();
      if (mounted) {
        // Reload all data
        context.read<AppProvider>().init();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Base de datos importada exitosamente'), backgroundColor: Color(0xFF00C48C)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al importar: $e'), backgroundColor: const Color(0xFFFF5C5C)),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // === Usuarios ===
          Text('Usuarios', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...provider.users.map((user) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                        onPressed: () => _editUser(user),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outlined, color: Color(0xFFFF5C5C), size: 20),
                        onPressed: () => _deleteUser(user),
                      ),
                    ],
                  ),
                ),
              )),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              onPressed: _createUser,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nuevo Usuario'),
            ),
          ),

          const SizedBox(height: 24),
          // === Respaldos ===
          Text('Respaldos', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Los respaldos automáticos se realizan cada día.', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text('Se guardan las últimas 30 copias.', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _exporting ? null : _export,
                          icon: _exporting
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.upload, size: 18),
                          label: const Text('Exportar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _importing ? null : _import,
                          icon: _importing
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.download, size: 18),
                          label: const Text('Importar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          // === Acerca de ===
          Text('Acerca de', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.favorite_outline, color: colorScheme.primary),
                  title: const Text('Apóyanos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ApoyanosScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.info_outline, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                  title: const Text('Versión 1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.copyright_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                  title: const Text('© 2026 Luis Jose Hernandez Lugo'),
                  subtitle: Text('Todos los derechos reservados', style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _createUser() {
    _showUserDialog();
  }

  void _editUser(User user) {
    _showUserDialog(user: user);
  }

  void _showUserDialog({User? user}) {
    final nameController = TextEditingController(text: user?.name ?? '');
    final currencyController = TextEditingController(text: user?.defaultCurrency ?? 'USD');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person_outline, color: Theme.of(context).colorScheme.primary, size: 24),
            const SizedBox(width: 8),
            Text(user != null ? 'Editar Usuario' : 'Nuevo Usuario'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: currencyController,
              decoration: const InputDecoration(labelText: 'Moneda', helperText: 'Código de 3 letras (ej: USD)'),
              maxLength: 3,
              textCapitalization: TextCapitalization.characters,
              validator: (v) {
                if (v == null || v.trim().length != 3) return 'Debe ser código de 3 letras';
                return null;
              },
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              final provider = context.read<AppProvider>();
              final newUser = User(
                id: user?.id,
                name: nameController.text.trim(),
                defaultCurrency: currencyController.text.trim().toUpperCase(),
              );
              if (user != null) {
                await provider.editUser(newUser);
              } else {
                await provider.addUser(newUser);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _deleteUser(User user) async {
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
    if (confirm == true) {
      if (mounted) context.read<AppProvider>().removeUser(user.id!);
    }
  }
}
