import 'package:flutter/material.dart';

import '../models/reporte.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import 'api_publicaciones_screen.dart';
import 'nuevo_reporte_screen.dart';
import 'reportes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Reporte> _reportes = [];

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  Future<void> _cargarReportes() async {
    final reportes = await DatabaseService.obtenerReportes();

    if (!mounted) return;

    setState(() {
      _reportes = reportes;
    });
  }

  Future<void> _abrirConsultaApi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ApiPublicacionesScreen()),
    );
  }

  Future<void> _abrirFormulario() async {
    final reporte = await Navigator.push<Reporte>(
      context,
      MaterialPageRoute(builder: (context) => const NuevoReporteScreen()),
    );

    if (!mounted || reporte == null) return;

    await DatabaseService.guardarReporte(reporte);

    await _cargarReportes();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reporte guardado correctamente'),
        backgroundColor: Colors.green,
      ),
    );

    try {
      await NotificationService.mostrarNotificacion(
        titulo: 'Reporte registrado',
        mensaje: 'Tu reporte "${reporte.titulo}" se guardó correctamente.',
      );
    } catch (e) {
      debugPrint('Error al mostrar notificación: $e');
    }
  }

  void _cambiarPantalla(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportesSincronizados = _reportes
        .where((reporte) => reporte.sincronizado)
        .length;

    final pages = [
      InicioContenido(
        onOpenApi: _abrirConsultaApi,
        onOpenReports: () => _cambiarPantalla(1),
        onCreateReport: _abrirFormulario,
        reportesCount: _reportes.length,
        sincronizadosCount: reportesSincronizados,
      ),
      const ReportesScreen(),
      const Center(child: Text('Configuración')),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _cambiarPantalla,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Reportes',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class InicioContenido extends StatelessWidget {
  final VoidCallback onCreateReport;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenApi;
  final int reportesCount;
  final int sincronizadosCount;

  const InicioContenido({
    super.key,
    required this.onOpenReports,
    required this.onCreateReport,
    required this.onOpenApi,
    required this.reportesCount,
    required this.sincronizadosCount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1769AA),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.assignment,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reporte Móvil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sistema de incidencias',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            '¡Bienvenido!',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Registra y consulta tus reportes de incidencias.',
            style: TextStyle(fontSize: 15, color: Colors.black54),
          ),
          const SizedBox(height: 25),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF1769AA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.campaign_outlined, color: Colors.white, size: 35),
                SizedBox(height: 15),
                Text(
                  '¿Encontraste una incidencia?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Ayúdanos a identificar problemas registrando una nueva incidencia.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                SizedBox(height: 15),
                Text(
                  'Utiliza el botón inferior para comenzar.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Resumen de actividad',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _resumenCard(
                  icon: Icons.assignment_outlined,
                  titulo: 'Reportes',
                  valor: reportesCount.toString(),
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _resumenCard(
                  icon: Icons.cloud_done_outlined,
                  titulo: 'Sincronizados',
                  valor: sincronizadosCount.toString(),
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Acciones rápidas',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE3F0FC),
                child: Icon(
                  Icons.add_a_photo_outlined,
                  color: Color(0xFF1769AA),
                ),
              ),
              title: const Text('Crear reporte'),
              subtitle: const Text('Registrar una nueva incidencia'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: onCreateReport,
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE5F5E9),
                child: Icon(Icons.list_alt, color: Colors.green),
              ),
              title: const Text('Consultar reportes'),
              subtitle: const Text('Revisar los reportes registrados'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: onOpenReports,
            ),
          ),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE3F0FC),
                child: Icon(
                  Icons.cloud_download_outlined,
                  color: Color(0xFF1769AA),
                ),
              ),
              title: const Text('Consultar API (GET)'),
              subtitle: const Text('Obtener publicaciones desde internet'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: onOpenApi,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumenCard({
    required IconData icon,
    required String titulo,
    required String valor,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              valor,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            Text(
              titulo,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
