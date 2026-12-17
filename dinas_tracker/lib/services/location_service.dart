import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  /// null = siap; selain itu pesan kesalahan.
  static Future<String?> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
      return 'Aktifkan layanan lokasi (GPS) terlebih dahulu';
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied) return 'Izin lokasi ditolak';
    if (perm == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return 'Izin lokasi ditolak permanen. Aktifkan di Pengaturan';
    }
    return null;
  }

  static Future<Position> current() => Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );

  /// Update setiap perangkat bergerak minimal 10 meter.
  static Stream<Position> stream() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

  static Future<String> address(double lat, double lng) async {
    try {
      final list = await placemarkFromCoordinates(lat, lng);
      if (list.isEmpty) return _coord(lat, lng);
      final p = list.first;
      return [p.street, p.subLocality, p.locality]
          .where((s) => s != null && s.isNotEmpty)
          .join(', ');
    } catch (_) {
      return _coord(lat, lng); // tanpa internet / layanan tidak ada
    }
  }

  static String _coord(double lat, double lng) =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  static String formatDistance(double m) => m < 1000
      ? '${m.round()} m'
      : '${(m / 1000).toStringAsFixed(2)} km';
}