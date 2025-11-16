import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; // Importa GoRouter para la navegación
import 'package:habitechs/presentation/providers/auth_provider.dart';

// --- ¡IMPORTA LAS PANTALLAS REALES! ---
import 'package:habitechs/presentation/screens/community/announcements_screen.dart';
import 'package:habitechs/presentation/screens/bookings/bookings_screen.dart';
import 'package:habitechs/presentation/screens/access/qr_screen.dart';
import 'package:habitechs/presentation/screens/community/tickets_screen.dart';

import 'package:iconsax/iconsax.dart';

// 1. La pantalla principal es un StatefulWidget (para guardar el índice)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

// 2. Esta es la ÚNICA clase State
class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0; // Estado para saber qué pestaña está activa

  // --- ¡LISTA CORREGIDA! ---
  // (Usamos los nombres de clase que SÍ EXISTEN)
  static const List<Widget> _widgetOptions = <Widget>[
    AnnouncementsScreen(), // Pestaña 0
    BookingsScreen(), // Pestaña 1
    QrScreen(), // Pestaña 2
    TicketsScreen(), // Pestaña 3
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // El body es la pantalla seleccionada de la lista
      // (Cada pantalla, como 'AnnouncementsScreen', tiene su propio AppBar)
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),

      // --- La Barra de Navegación Inferior ---
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Iconsax.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.calendar_1),
            label: 'Reservas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.scan_barcode),
            label: 'Mi QR',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.message_question),
            label: 'Tickets',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,

        // Estilos para que se vea bien
        type: BottomNavigationBarType.fixed, // Muestra los labels siempre
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
      ),

      // --- ¡TU PUERTA DE SALIDA (en el Drawer)! ---
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero, // Importante para el header
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Usuario Residente'),
              accountEmail: Text(
                  'residente@habitechs.com'), // (Podemos cargar esto desde la API)
              currentAccountPicture: CircleAvatar(
                child: Icon(Iconsax.user, size: 40),
              ),
            ),

            // Botón para "Mi Deuda"
            ListTile(
              leading: const Icon(Iconsax.wallet_money),
              title: const Text('Mi Deuda / Pagos'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                context.push('/debt'); // Navega a la pantalla de Deudas
              },
            ),

            // --- ¡AQUÍ ESTÁ LA PUERTA DE SALIDA! ---
            ListTile(
              leading: const Icon(Iconsax.logout),
              title: const Text('Cerrar Sesión'),
              onTap: () {
                Navigator.pop(context); // Cierra el drawer
                // Llama al cerebro para hacer logout
                ref.read(authProvider.notifier).logout();
              },
            )
            // --- ---
          ],
        ),
      ),
    );
  }
}
