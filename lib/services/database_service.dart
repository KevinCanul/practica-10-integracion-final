
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/reporte.dart';

class DatabaseService {
  static const String _claveReportes = 'reportes_guardados';

  // Obtener todos los reportes almacenados.
  static Future<List<Reporte>> obtenerReportes() async {
    final preferencias = await SharedPreferences.getInstance();

    final datos = preferencias.getString(_claveReportes);

    if (datos == null || datos.isEmpty) {
      return [];
    }

    final List<dynamic> lista = jsonDecode(datos);

    return lista.map((elemento) {
      return Reporte.fromJson(Map<String, dynamic>.from(elemento));
    }).toList();
  }

  // Guardar un nuevo reporte.
  static Future<void> guardarReporte(Reporte reporte) async {
    final preferencias = await SharedPreferences.getInstance();

    final reportes = await obtenerReportes();

    reportes.add(reporte);

    final datos = jsonEncode(
      reportes.map((reporte) => reporte.toJson()).toList(),
    );

    await preferencias.setString(_claveReportes, datos);
  }

  // Eliminar un reporte por su identificador.
  static Future<void> eliminarReporte(String id) async {
    final preferencias = await SharedPreferences.getInstance();

    final reportes = await obtenerReportes();

    reportes.removeWhere((reporte) => reporte.id == id);

    final datos = jsonEncode(
      reportes.map((reporte) => reporte.toJson()).toList(),
    );

    await preferencias.setString(_claveReportes, datos);
  }

  // Marcar un reporte como sincronizado.
  static Future<void> marcarComoSincronizado(String id) async {
    final preferencias = await SharedPreferences.getInstance();

    final reportes = await obtenerReportes();

    final indice = reportes.indexWhere(
      (reporte) => reporte.id == id,
    );

    if (indice == -1) {
      throw Exception('No se encontró el reporte que se desea actualizar');
    }

    final reporteAnterior = reportes[indice];

    final reporteActualizado = Reporte(
      id: reporteAnterior.id,
      titulo: reporteAnterior.titulo,
      descripcion: reporteAnterior.descripcion,
      categoria: reporteAnterior.categoria,
      imagen: reporteAnterior.imagen,
      latitud: reporteAnterior.latitud,
      longitud: reporteAnterior.longitud,
      fecha: reporteAnterior.fecha,
      sincronizado: true,
    );

    reportes[indice] = reporteActualizado;

    final datos = jsonEncode(
      reportes.map((reporte) => reporte.toJson()).toList(),
    );

    await preferencias.setString(_claveReportes, datos);
  }

  // Obtener únicamente los reportes pendientes de sincronización.
  static Future<List<Reporte>> obtenerReportesPendientes() async {
    final reportes = await obtenerReportes();

    return reportes.where((reporte) => !reporte.sincronizado).toList();
  }
}
