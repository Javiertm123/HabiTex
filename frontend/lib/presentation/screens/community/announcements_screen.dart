import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitechs/presentation/providers/announcement_provider.dart';
import 'package:habitechs/presentation/providers/auth_provider.dart'; // <-- AÑADIDO
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anuncios de la Comunidad'),

        // --- ¡AQUÍ ESTÁ TU PUERTA DE SALIDA! ---
        actions: [
          IconButton(
            icon: const Icon(Iconsax.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          )
        ],
        // --- FIN DE LA MODIFICACIÓN ---
      ),
      body: announcementsAsync.when(
        loading: () => Center(
          // (Plan B: CircularProgressIndicator() si falla Lottie)
          child: Lottie.asset('assets/animations/loading.json', width: 150),
        ),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error al cargar anuncios: ${err.toString()}'),
              ElevatedButton(
                onPressed: () => ref.invalidate(announcementsProvider),
                child: const Text('Reintentar'),
              )
            ],
          ),
        ),
        data: (announcements) {
          if (announcements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // (Plan B: Icon(Iconsax.notification_bing) si falla Lottie)
                  Lottie.asset('assets/animations/empty.json', width: 250),
                  const Text(
                    'No hay anuncios por ahora',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(announcementsProvider),
            child: ListView.builder(
              itemCount: announcements.length,
              itemBuilder: (context, index) {
                final announcement = announcements[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: const Icon(Iconsax.notification),
                    title: Text(announcement.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(announcement.content),
                        const SizedBox(height: 8),
                        Text(
                          'Publicado por: ${announcement.authorEmail}',
                          style: const TextStyle(
                              fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
