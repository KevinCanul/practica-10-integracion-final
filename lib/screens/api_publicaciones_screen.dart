import 'package:flutter/material.dart';

import '../services/api_service.dart';

class ApiPublicacionesScreen extends StatefulWidget {
  const ApiPublicacionesScreen({super.key});

  @override
  State<ApiPublicacionesScreen> createState() => _ApiPublicacionesScreenState();
}

class _ApiPublicacionesScreenState extends State<ApiPublicacionesScreen> {
  late Future<List<dynamic>> _solicitud;

  @override
  void initState() {
    super.initState();
    _solicitud = ApiService.obtenerPublicaciones();
  }

  void _recargarPublicaciones() {
    setState(() {
      _solicitud = ApiService.obtenerPublicaciones();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de API (GET)'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _recargarPublicaciones,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar publicaciones',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _solicitud,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Consultando publicaciones...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 55, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text(
                      'No se pudieron cargar las publicaciones',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _recargarPublicaciones,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final publicaciones = snapshot.data ?? [];

          if (publicaciones.isEmpty) {
            return const Center(
              child: Text('No hay publicaciones disponibles.'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _recargarPublicaciones();
              await _solicitud;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: publicaciones.length,
              itemBuilder: (context, index) {
                final publicacion =
                    publicaciones[index] as Map<String, dynamic>;

                final id = publicacion['id'];
                final userId = publicacion['userId'];
                final titulo = publicacion['title'] ?? '';
                final contenido = publicacion['body'] ?? '';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFFE3F0FC),
                              child: Text(
                                '$id',
                                style: const TextStyle(
                                  color: Color(0xFF1769AA),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                titulo.toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          contenido.toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'ID de usuario: $userId',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
