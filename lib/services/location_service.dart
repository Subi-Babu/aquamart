import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../core/config/app_config.dart';

class LocationSearchResult {
  const LocationSearchResult({
    required this.displayName,
    required this.point,
  });

  final String displayName;
  final LatLng point;
}

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  static const LatLng defaultLocation = LatLng(12.9716, 77.5946); // Bengaluru

  Future<LatLng> getCurrentLatLng() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return defaultLocation;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return defaultLocation;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return defaultLocation;
    }
  }

  Future<String> reverseGeocode(LatLng point) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': point.latitude.toStringAsFixed(6),
        'lon': point.longitude.toStringAsFixed(6),
      });
      final response = await http.get(
        uri,
        headers: {'User-Agent': AppConfig.osmUserAgent},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final display = data['display_name'] as String?;
        if (display != null && display.isNotEmpty) {
          return display;
        }
      }
    } catch (_) {}
    return 'Lat ${point.latitude.toStringAsFixed(4)}, Lng ${point.longitude.toStringAsFixed(4)}';
  }

  Future<List<LocationSearchResult>> searchAddress(String query) async {
    final q = query.trim();
    if (q.length < 3) return const [];
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': q,
        'format': 'jsonv2',
        'limit': '5',
      });
      final response = await http.get(
        uri,
        headers: {'User-Agent': AppConfig.osmUserAgent},
      );
      if (response.statusCode == 200) {
        final items = jsonDecode(response.body) as List<dynamic>;
        return items.map((e) {
          final m = e as Map<String, dynamic>;
          return LocationSearchResult(
            displayName: m['display_name'] as String? ?? q,
            point: LatLng(
              double.tryParse(m['lat']?.toString() ?? '') ?? 12.9716,
              double.tryParse(m['lon']?.toString() ?? '') ?? 77.5946,
            ),
          );
        }).toList();
      }
    } catch (_) {}
    return const [];
  }
}
