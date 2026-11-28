
import 'package:flutter/material.dart';

import 'services/notification_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.inicializar();
  await NotificationService.solicitarPermisos();

  runApp(const ReporteApp());
}

class ReporteApp extends StatelessWidget {
  const ReporteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reporte Móvil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769AA),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
