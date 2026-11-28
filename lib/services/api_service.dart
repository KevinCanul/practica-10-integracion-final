import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/reporte.dart';

class ApiService {
  static const String _baseUrl =
      'https://jsonplaceholder.typicode.com';

  static Future<List<dynamic>> obtenerPublicaciones() async {
    final respuesta = await http
        .get(Uri.parse('$_baseUrl/posts'))
        .timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 200) {
      return jsonDecode(respuesta.body) as List<dynamic>;
    }

    throw Exception(
      'Error al consultar la API: ${respuesta.statusCode}',
    );
  }

  static Future<bool> enviarReporte(Reporte reporte) async {
    final respuesta = await http
        .post(
          Uri.parse('$_baseUrl/posts'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode({
            'title': reporte.titulo,
            'body': reporte.descripcion,
            'category': reporte.categoria,
            'date': reporte.fecha.toIso8601String(),
            'userId': 1,
          }),
        )
        .timeout(const Duration(seconds: 15));

    return respuesta.statusCode == 201;
  }
}
