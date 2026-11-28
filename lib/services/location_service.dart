
import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<Position> obtenerUbicacion() async {
    // Comprobar si el servicio de ubicación está activo.
    final servicioActivo = await Geolocator.isLocationServiceEnabled();

    if (!servicioActivo) {
      throw Exception('El servicio de ubicación está desactivado.');
    }

    // Comprobar los permisos.
    LocationPermission permiso = await Geolocator.checkPermission();

    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }

    if (permiso == LocationPermission.denied) {
      throw Exception('No se concedió el permiso de ubicación.');
    }

    if (permiso == LocationPermission.deniedForever) {
      throw Exception(
        'El permiso de ubicación fue denegado permanentemente.',
      );
    }

    // Obtener las coordenadas actuales.
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
}
