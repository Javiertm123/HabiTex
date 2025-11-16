import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habitechs/presentation/providers/auth_provider.dart';
import 'package:iconsax/iconsax.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout(); // Botón de Salida
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildAdminButton(
            context: context,
            icon: Iconsax.notification,
            label: 'Publicar Anuncio',
            onTap: () {
              context.push('/admin/create-announcement');
            },
          ),
          _buildAdminButton(
            context: context,
            icon: Iconsax.message_question,
            label: 'Gestionar Tickets',
            onTap: () {
              context.push('/admin/manage-tickets');
            },
          ),
          _buildAdminButton(
            context: context,
            icon: Iconsax.money_send,
            label: 'Cargar Expensas',
            onTap: () {
              context.push('/admin/create-expense');
            },
          ),
          _buildAdminButton(
            context: context,
            icon: Iconsax.money_tick,
            label: 'Gestionar Pagos (Simulado)',
            onTap: () {
              context.push('/admin/manage-expenses');
            },
          ),
          _buildAdminButton(
            context: context,
            icon: Iconsax.security_user,
            label: 'Asignar Roles (Guardia)',
            onTap: () {
              context.push('/admin/manage-roles');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdminButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(label, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Iconsax.arrow_right_3),
        onTap: onTap,
      ),
    );
  }
}
