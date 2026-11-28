import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/reporte.dart';
import '../services/database_service.dart';
import '../services/api_service.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  List<Reporte> _reportes = [];
  bool _cargando = true;
  bool _sincronizando = false;

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  Future<void> _cargarReportes() async {
    try {
      final reportes = await DatabaseService.obtenerReportes();

      // Ordenar del más reciente al más antiguo.
      reportes.sort((a, b) => b.fecha.compareTo(a.fecha));

      if (!mounted) return;

      setState(() {
        _reportes = reportes;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al cargar reportes: $e')));
    }
  }

  Future<void> _sincronizarReportes() async {
    if (_sincronizando) return;

    final pendientes = await DatabaseService.obtenerReportesPendientes();

    if (!mounted) return;

    if (pendientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay reportes pendientes de sincronización'),
        ),
      );
      return;
    }

    setState(() {
      _sincronizando = true;
    });

    int exitosos = 0;
    int fallidos = 0;

    for (final reporte in pendientes) {
      try {
        final enviado = await ApiService.enviarReporte(reporte);

        if (enviado) {
          await DatabaseService.marcarComoSincronizado(reporte.id);
          exitosos++;
        } else {
          fallidos++;
        }
      } catch (e) {
        debugPrint('Error al sincronizar ${reporte.id}: $e');
        fallidos++;
      }
    }

    if (!mounted) return;

    await _cargarReportes();

    if (!mounted) return;

    setState(() {
      _sincronizando = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sincronización terminada: $exitosos exitosos y $fallidos fallidos.',
        ),
        duration: const Duration(seconds: 5),
        backgroundColor: fallidos == 0 ? Colors.green : Colors.orange,
      ),
    );
  }

  Future<void> _eliminarReporte(String id) async {
    await DatabaseService.eliminarReporte(id);
    await _cargarReportes();

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Reporte eliminado')));
  }

  Uint8List? _decodificarImagen(String? imagen) {
    if (imagen == null || imagen.isEmpty) {
      return null;
    }

    try {
      return base64Decode(imagen);
    } catch (e) {
      debugPrint('Error al decodificar fotografía: $e');
      return null;
    }
  }

  String _formatearFecha(DateTime fecha) {
    final local = fecha.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  Widget _construirFotografia(String? imagen) {
    final bytes = _decodificarImagen(imagen);

    if (bytes == null) {
      return Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 45,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text('Sin fotografía'),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.memory(
        bytes,
        width: double.infinity,
        height: 190,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const SizedBox(
            height: 100,
            child: Center(child: Text('No se pudo mostrar la fotografía')),
          );
        },
      ),
    );
  }

  Widget _construirEstado(Reporte reporte) {
    final sincronizado = reporte.sincronizado;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: sincronizado ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            sincronizado ? Icons.cloud_done : Icons.cloud_upload_outlined,
            size: 16,
            color: sincronizado ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 5),
          Text(
            sincronizado ? 'Sincronizado' : 'Pendiente',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: sincronizado
                  ? Colors.green.shade800
                  : Colors.orange.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirResumen() {
    final pendientes = _reportes.where((r) => !r.sincronizado).length;

    final sincronizados = _reportes.where((r) => r.sincronizado).length;

    return Card(
      elevation: 0,
      color: const Color(0xFFEAF3FC),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sincronización de reportes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _contador('Pendientes', pendientes, Colors.orange),
                ),
                Expanded(
                  child: _contador(
                    'Sincronizados',
                    sincronizados,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _sincronizando || pendientes == 0
                    ? null
                    : _sincronizarReportes,
                icon: _sincronizando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
                label: Text(
                  _sincronizando ? 'Sincronizando...' : 'Sincronizar reportes',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1769AA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'La sincronización utiliza una API pública de pruebas.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contador(String titulo, int cantidad, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          cantidad.toString(),
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          titulo,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _construirTarjeta(Reporte reporte) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE3F0FC),
                  child: Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF1769AA),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    reporte.titulo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar reporte',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _eliminarReporte(reporte.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _construirEstado(reporte),
            const SizedBox(height: 12),
            Text(
              'Categoría: ${reporte.categoria}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1769AA),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Descripción',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(reporte.descripcion),
            const SizedBox(height: 15),
            const Text(
              'Fotografía',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _construirFotografia(reporte.imagen),
            const SizedBox(height: 15),
            const Divider(),
            const Text(
              'Ubicación del reporte',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (reporte.latitud != null && reporte.longitud != null) ...[
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Latitud: ${reporte.latitud}')),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(
                    Icons.explore_outlined,
                    color: Color(0xFF1769AA),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Longitud: ${reporte.longitud}')),
                ],
              ),
            ] else
              const Text(
                'No se registró ubicación para este reporte.',
                style: TextStyle(color: Colors.grey),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatearFecha(reporte.fecha),
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _cargarReportes,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _construirResumen(),
          const SizedBox(height: 12),
          if (_reportes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Column(
                children: [
                  Icon(Icons.assignment_outlined, size: 70, color: Colors.grey),
                  SizedBox(height: 15),
                  Text(
                    'No hay reportes registrados',
                    style: TextStyle(fontSize: 17, color: Colors.grey),
                  ),
                ],
              ),
            )
          else
            ..._reportes.map(_construirTarjeta),
        ],
      ),
    );
  }
}
