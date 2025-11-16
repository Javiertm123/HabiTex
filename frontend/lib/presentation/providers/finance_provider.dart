import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitechs/data/models/expense.dart';
import 'package:habitechs/data/repositories/finance_repository.dart';

// --- Provider para la LISTA de deudas (DEL RESIDENTE) ---
// Este es el provider que tu 'manage_expenses_screen' está buscando
final myDebtProvider = FutureProvider.autoDispose<List<Expense>>((ref) async {
  final repo = ref.watch(financeRepoProvider);
  return repo.getMyDebt();
});

// (Omitimos el 'paymentActionProvider' de Stripe/MP, como acordamos)
