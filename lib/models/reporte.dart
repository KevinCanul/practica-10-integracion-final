class Reporte {
  final String id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final String? imagen;
  final double? latitud;
  final double? longitud;
  final DateTime fecha;
  final bool sincronizado;

  Reporte({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    this.imagen,
    this.latitud,
    this.longitud,
    required this.fecha,
    this.sincronizado = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'categoria': categoria,
      'imagen': imagen,
      'latitud': latitud,
      'longitud': longitud,
      'fecha': fecha.toIso8601String(),
      'sincronizado': sincronizado,
    };
  }

  factory Reporte.fromJson(Map<String, dynamic> json) {
    return Reporte(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String,
      categoria: json['categoria'] as String,
      imagen: json['imagen'] as String?,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
      fecha: DateTime.parse(json['fecha'] as String),
      sincronizado: json['sincronizado'] as bool? ?? false,
    );
  }
}
