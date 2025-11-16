import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habitechs/presentation/providers/auth_provider.dart';
import 'package:iconsax/iconsax.dart';

class GuardHomeScreen extends ConsumerWidget {
  const GuardHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Guardia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout(); // Botón de Salida
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Botón 1: Escanear QR
            _buildMenuButton(
              context: context,
              icon: Iconsax.scan_barcode,
              label: 'Escanear QR de Visita',
              onTap: () {
                context
                    .push('/guard/scan-qr'); // Navegar a la pantalla de escaneo
              },
            ),
            const SizedBox(height: 20),

            // Botón 2: Registrar Paquete
            _buildMenuButton(
              context: context,
              icon: Iconsax.box_add,
              label: 'Registrar Paquete',
              onTap: () {
                // (Crearemos esta ruta en el siguiente paso)
                // context.push('/guard/register-parcel');
              },
            ),
          ],
        ),
      ),
    );
  }

  // Helper: Widget de Botón
  Widget _buildMenuButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      child: Column(
        children: [
          Icon(icon, size: 60),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}
