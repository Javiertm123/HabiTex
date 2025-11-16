import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitechs/data/models/expense.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';

// --- ¡IMPORT AÑADIDO! (Soluciona el error de 'DateFormat') ---
import 'package:intl/intl.dart';
// --- ¡IMPORT ELIMINADO! (Ya no necesitamos 'paymentActionProvider') ---
import 'package:habitechs/presentation/providers/finance_provider.dart';
// --- ¡IMPORT ELIMINADO! (Ya no necesitamos 'go_router') ---

class DebtScreen extends ConsumerWidget {
  const DebtScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solo "miramos" el provider que lista las deudas
    final debtAsync = ref.watch(myDebtProvider);

    // --- ¡ELIMINADO! ---
    // Ya no necesitamos "escuchar" al 'paymentActionProvider'
    // ref.listen<AsyncValue<String?>>(paymentActionProvider, ...);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Deudas Pendientes'),
      ),
      body: debtAsync.when(
        loading: () => Center(
          child: Lottie.asset('assets/animations/loading.json', width: 150),
        ),
        error: (err, stack) => Center(
          child: Text('Error: ${err.toString()}'),
        ),
        data: (debts) {
          if (debts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/animations/empty.json', width: 250),
                  const Text('¡Estás al día con tus pagos!',
                      style: TextStyle(fontSize: 18)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myDebtProvider),
            child: ListView.builder(
              itemCount: debts.length,
              itemBuilder: (context, index) {
                final debt = debts[index];
                // Pasamos 'ref' solo por si lo necesitamos en el futuro
                return _buildDebtCard(context, ref, debt);
              },
            ),
          );
        },
      ),
    );
  }

  // Helper: Card de Deuda (¡ACTUALIZADO!)
  Widget _buildDebtCard(BuildContext context, WidgetRef ref, Expense debt) {
    // --- ¡ELIMINADO! ---
    // Ya no "miramos" el 'paymentState'
    // final paymentState = ref.watch(paymentActionProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(debt.title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(debt.description),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monto:',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Bs. ${debt.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Vence:',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                // ¡Este 'DateFormat' ahora funcionará!
                Text(DateFormat('dd/MM/yyyy').format(debt.dueDate)),
              ],
            ),
            const SizedBox(height: 16),

            // --- CÓDIGO ACTUALIZADO (Sin botón de pago) ---
            // Como acordamos, el Residente no puede pagar, solo el Admin
            // marca el pago como "Simulado".
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8)),
              child: const Row(
                children: [
                  Icon(Iconsax.info_circle, size: 18, color: Colors.black54),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Contacta a administración para realizar el pago.',
                      style: TextStyle(
                          fontStyle: FontStyle.italic, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
            // -------------------------------------------
          ],
        ),
      ),
    );
  }
}
