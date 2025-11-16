class AppConfig {
  // ¡¡CRÍTICO!!
  // Esta es la IP especial para el Emulador de Android
  // Si usas un Emulador iOS, puedes usar 'http://localhost:5100'
  // Si usas un teléfono físico, cambia esto por la IP de tu PC en la red
  // (ej. 'http://192.168.1.5:5100')

  // --- CAMBIO PARA WEB (CHROME) ---
  // Tu navegador Chrome SÍ puede ver 'localhost' directamente.
  static const String apiBaseUrl = 'http://localhost:5100';
}
