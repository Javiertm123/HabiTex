import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitechs/data/models/ticket.dart';
import 'package:habitechs/presentation/providers/ticket_provider.dart';
import 'package:habitechs/presentation/providers/auth_provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  // --- ¡AQUÍ ESTÁ LA TRADUCCIÓN! (Paso 1) ---
  // Un "helper" simple para traducir los estados
  String _translateStatus(String status) {
    switch (status) {
      case 'Open':
        return 'Abierto';
      case 'InProgress':
        return 'En Progreso';
      case 'Closed':
        return 'Cerrado';
      default:
        return status; // Devuelve el original si no lo conocemos
    }
  }
  // --- FIN DE LA TRADUCCIÓN (Paso 1) ---

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(myTicketsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tickets de Soporte'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          )
        ],
      ),
      body: ticketsAsync.when(
        loading: () => Center(
          child: Lottie.asset('assets/animations/loading.json', width: 150),
        ),
        error: (err, stack) => Center(
          child: Text('Error: ${err.toString()}'),
        ),
        data: (tickets) {
          if (tickets.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/animations/empty.json', width: 250),
                  const Text(
                    'No tienes tickets reportados',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myTicketsProvider),
            child: ListView.builder(
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                // Pasamos el ticket al helper
                return _buildTicketCard(context, ticket);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Iconsax.add),
        onPressed: () {
          _showCreateTicketSheet(context, ref);
        },
      ),
    );
  }

  // Helper: Widget de la tarjeta de Ticket
  Widget _buildTicketCard(BuildContext context, Ticket ticket) {
    final Color statusColor;
    final IconData statusIcon;
    switch (ticket.status) {
      case 'Open':
        statusColor = Colors.green;
        statusIcon = Iconsax.clock;
        break;
      case 'InProgress':
        statusColor = Colors.orange;
        statusIcon = Iconsax.setting_3;
        break;
      default: // Closed
        statusColor = Colors.grey;
        statusIcon = Iconsax.tick_circle;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor, size: 40),
        title: Text(ticket.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(ticket.description,
            maxLines: 2, overflow: TextOverflow.ellipsis),

        // --- ¡AQUÍ ESTÁ LA TRADUCCIÓN! (Paso 2) ---
        // Usamos nuestro helper _translateStatus
        trailing: Text(
          _translateStatus(ticket.status),
          style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
        ),
        // --- FIN DE LA TRADUCCIÓN (Paso 2) ---
      ),
    );
  }

  // (El helper _showCreateTicketSheet sigue igual)
  void _showCreateTicketSheet(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Consumer(
          builder: (context, modalRef, child) {
            final actionState = modalRef.watch(ticketActionProvider);

            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Reportar Nuevo Ticket',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                        labelText: 'Asunto (ej. Foco quemado)'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                        labelText: 'Descripción del problema'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: actionState.isLoading
                        ? null
                        : () async {
                            await ref
                                .read(ticketActionProvider.notifier)
                                .createTicket(
                                  titleController.text,
                                  descController.text,
                                );

                            if (context.mounted &&
                                !ref.read(ticketActionProvider).hasError) {
                              Navigator.pop(context);
                            }
                          },
                    child: actionState.isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Enviar Reporte'),
                  ),
                  if (actionState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Text(
                        "Error: ${actionState.error.toString()}",
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
