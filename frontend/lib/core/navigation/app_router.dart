import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitechs/data/storage/secure_storage_service.dart'; // ¡Importante para leer el Rol!
import 'package:habitechs/presentation/providers/auth_provider.dart';

// --- Importar TODAS las pantallas de la App ---

// Auth
import 'package:habitechs/presentation/screens/auth/login_screen.dart';
import 'package:habitechs/presentation/screens/splash/splash_screen.dart';

// Residente
import 'package:habitechs/presentation/screens/home/home_screen.dart';
import 'package:habitechs/presentation/screens/finance/debt_screen.dart';
// (Omitimos 'payment_webview_screen' como acordamos)

// Guardia
import 'package:habitechs/presentation/screens/guard/guard_home_screen.dart';
import 'package:habitechs/presentation/screens/guard/scan_qr_screen.dart';
import 'package:habitechs/presentation/screens/guard/register_parcel_screen.dart';

// Admin
import 'package:habitechs/presentation/screens/admin/admin_home_screen.dart';
import 'package:habitechs/presentation/screens/admin/manage_tickets_screen.dart';
import 'package:habitechs/presentation/screens/admin/create_announcement_screen.dart';
import 'package:habitechs/presentation/screens/admin/create_expense_screen.dart';
import 'package:habitechs/presentation/screens/admin/manage_roles_screen.dart';
import 'package:habitechs/presentation/screens/admin/manage_expenses_screen.dart';

// 1. El proveedor del enrutador
final routerProvider = Provider<GoRouter>((ref) {
  // Escucha el estado de autenticación (Logueado/No Logueado)
  final authState = ref.watch(authProvider);
  // Accede a la "bóveda" para poder leer el Rol
  final storage = ref.read(secureStorageProvider);

  return GoRouter(
    // 2. Lógica de Redirección (¡ACTUALIZADA CON ROLES!)
    redirect: (BuildContext context, GoRouterState state) async {
      // <-- ¡Ahora es async!

      final location = state.matchedLocation;

      // Si aún no sabemos si está logueado, muestra el Splash
      if (authState == AuthStatus.unknown) {
        return '/splash';
      }

      // Si no está logueado Y NO está yendo a /login, redirige a /login
      if (authState == AuthStatus.unauthenticated) {
        return location == '/login' ? null : '/login';
      }

      // Si SÍ está logueado
      if (authState == AuthStatus.authenticated) {
        // Leemos el ROL guardado en la bóveda
        final role = await storage.readRole();

        // Redirigir si está en la página de login/splash
        if (location == '/login' || location == '/splash') {
          // --- ¡LÓGICA DE ROL! ---
          if (role == 'Guardia') {
            return '/guard/home'; // Redirige a la App Guardia
          }
          if (role == 'Admin') {
            return '/admin/home'; // Redirige a la App Admin
          }
          // Por defecto, va al home del Residente
          return '/home';
        }
      }

      return null; // Sin redirección
    },

    // 3. Definición de TODAS las Rutas
    routes: [
      // --- Rutas Base ---
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // --- Rutas de Residente ---
      GoRoute(
        path: '/home', // El "home" del Residente
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/debt', // Pantalla "Mi Deuda"
        builder: (context, state) => const DebtScreen(),
      ),
      // (Omitimos la ruta '/payment' de Stripe/MP como acordamos)

      // --- Rutas de Guardia ---
      GoRoute(
        path: '/guard/home',
        builder: (context, state) => const GuardHomeScreen(),
      ),
      GoRoute(
        path: '/guard/scan-qr',
        builder: (context, state) => const ScanQrScreen(),
      ),
      GoRoute(
        path: '/guard/register-parcel',
        builder: (context, state) => const RegisterParcelScreen(),
      ),

      // --- Rutas de Admin ---
      GoRoute(
        path: '/admin/home',
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/manage-tickets',
        builder: (context, state) => const ManageTicketsScreen(),
      ),
      GoRoute(
        path: '/admin/create-announcement',
        builder: (context, state) => const CreateAnnouncementScreen(),
      ),
      GoRoute(
        path: '/admin/create-expense',
        builder: (context, state) => const CreateExpenseScreen(),
      ),
      GoRoute(
        path: '/admin/manage-roles',
        builder: (context, state) => const ManageRolesScreen(),
      ),
      GoRoute(
        path: '/admin/manage-expenses',
        builder: (context, state) => const ManageExpensesScreen(),
      ),
    ],
    // Ruta inicial (GoRouter redirigirá según la lógica de arriba)
    initialLocation: '/splash',
  );
});
