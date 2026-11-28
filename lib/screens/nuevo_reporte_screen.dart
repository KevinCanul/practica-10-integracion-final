import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/reporte.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  Position? _ubicacion;
  bool _obteniendoUbicacion = false;
  Uint8List? _imagenBytes;

  String? _categoria;

  final List<String> _categorias = [
    'Infraestructura',
    'Alumbrado público',
    'Limpieza',
    'Seguridad',
    'Transporte',
    'Otros',
  ];
  Future<void> _obtenerUbicacion() async {
    setState(() {
      _obteniendoUbicacion = true;
    });
    try {
    final posicion = await LocationService.obtenerUbicacion();
    if (!mounted) return;
        
    setState(() {
      _ubicacion = posicion;
    });
          
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ubicación obtenida correctamente.'),
      ),
    );
  } catch (e) {
    if (!mounted) return;
          
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al obtener ubicación: $e'),
      ),
    );
  }
  finally {
    if (mounted) {
      setState(() {
        _obteniendoUbicacion = false;
      });
    }
  }
}

  Future<void> _seleccionarImagen(ImageSource origen) async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: origen,
        imageQuality: 75,
        maxWidth: 1200,
      );

      if (imagen != null) {
        final bytes = await imagen.readAsBytes();

        if (!mounted) return;

        setState(() {
          _imagenBytes = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo seleccionar la imagen: $e'),
        ),
      );
    }
  }

  void _eliminarImagen() {
    setState(() {
      _imagenBytes = null;
    });
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _guardarReporte() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nuevoReporte = Reporte(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      categoria: _categoria!,
      imagen: _imagenBytes == null
          ? null
          : base64Encode(_imagenBytes!),
      latitud: _ubicacion?.latitude,
      longitud: _ubicacion?.longitude,
      fecha: DateTime.now(),
    );

    if (!mounted) return;

    Navigator.pop(context, nuevoReporte);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo reporte'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Registrar incidencia',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Completa la información para registrar tu reporte.',
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 25),

              const Text(
                'Título de la incidencia',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _tituloController,
                maxLength: 60,
                decoration: InputDecoration(
                  hintText: 'Ej. Lámpara sin funcionamiento',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el título de la incidencia';
                  }

                  if (value.trim().length < 5) {
                    return 'El título debe tener al menos 5 caracteres';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              const Text(
                'Descripción',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _descripcionController,
                maxLines: 5,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Describe detalladamente el problema...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa una descripción';
                  }

                  if (value.trim().length < 10) {
                    return 'Describe la incidencia con al menos 10 caracteres';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              const Text(
                'Categoría',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: _categoria,
                isExpanded: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                hint: const Text('Selecciona una categoría'),
                items: _categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _categoria = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecciona una categoría';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              Text(
                'Fotografía del reporte',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _seleccionarImagen(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Tomar foto'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _seleccionarImagen(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galería'),
                    ),
                  ),
                ],
              ),

              if (_imagenBytes != null) ...[
                const SizedBox(height: 15),

                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    color: Colors.black12,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.memory(
                        _imagenBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _eliminarImagen,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Eliminar fotografía'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              
              Text(
                'Ubicación del reporte',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _obteniendoUbicacion ? null : _obtenerUbicacion,
                  icon: _obteniendoUbicacion
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Icon(Icons.location_on),
                  label: Text(
                    _obteniendoUbicacion
                    ? 'Obteniendo ubicación...'
                    : 'Obtener ubicación actual',
                  ),
                ),
              ),
              
              if (_ubicacion != null) ...[
                const SizedBox(height: 10),
                
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Ubicación obtenida',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Latitud: ${_ubicacion!.latitude}'),
                      Text('Longitud: ${_ubicacion!.longitude}'),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFF1769AA),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'La fecha y hora se registrarán automáticamente.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _guardarReporte,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text(
                    'Registrar reporte',
                    style: TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1769AA),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
