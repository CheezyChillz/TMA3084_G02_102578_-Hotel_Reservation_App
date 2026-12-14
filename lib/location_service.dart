import 'package:geolocator/geolocator.dart';

class HotelPin {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  const HotelPin({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

class NearestHotelResult {
  final HotelPin hotel;
  final double distanceMeters;

  const NearestHotelResult({
    required this.hotel,
    required this.distanceMeters,
  });
}

class LocationLookupException implements Exception {
  final String message;
  final bool permissionDenied;

  const LocationLookupException(this.message, {this.permissionDenied = false});
}

Future<Position> fetchCurrentLocation() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw const LocationLookupException(
      'Location services are turned off. Please enable location in device settings.',
    );
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const LocationLookupException(
      'Location permission denied. You can still view the map and hotels, or grant permission to find the nearest hotel.',
      permissionDenied: true,
    );
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );
}

NearestHotelResult? findNearestHotel(Position userPos, List<HotelPin> hotels) {
  if (hotels.isEmpty) return null;

  HotelPin? closestHotel;
  double? shortestMeters;

  for (final hotel in hotels) {
    final meters = Geolocator.distanceBetween(
      userPos.latitude,
      userPos.longitude,
      hotel.latitude,
      hotel.longitude,
    );

    if (shortestMeters == null || meters < shortestMeters) {
      shortestMeters = meters;
      closestHotel = hotel;
    }
  }

  if (closestHotel == null || shortestMeters == null) return null;
  return NearestHotelResult(hotel: closestHotel, distanceMeters: shortestMeters);
}