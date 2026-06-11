import 'package:geolocator/geolocator.dart';

class UserLocation {
  const UserLocation({required this.latitude, required this.longitude});

  factory UserLocation.fromPosition(Position position) {
    return UserLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  final double latitude;
  final double longitude;
}

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

Future<UserLocation> getCurrentUserLocation() async {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    throw const LocationException('Konum izni verilmedi.');
  }

  if (permission == LocationPermission.deniedForever) {
    throw const LocationException(
      'Konum izni kalıcı olarak kapalı. Ayarlardan izin ver.',
    );
  }

  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null) return UserLocation.fromPosition(lastKnown);
    throw const LocationException('Cihaz konum servisi kapalı.');
  }

  Position position;
  try {
    position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 20),
      ),
    );
  } catch (_) {
    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown == null) {
      throw const LocationException(
        'Konum alınamadı. Konum servisini kontrol et.',
      );
    }
    position = lastKnown;
  }

  return UserLocation.fromPosition(position);
}
