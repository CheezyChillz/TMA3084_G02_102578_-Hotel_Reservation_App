import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'location_service.dart';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({super.key, this.hotelsStream, this.onMoveMap});

  /// Optional stream override for tests or alternate data sources.
  final Stream<List<HotelPin>>? hotelsStream;

  /// Optional map movement callback for widget tests.
  final void Function(LatLng center, double zoom)? onMoveMap;

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  static const LatLng _fcsitCenter = LatLng(1.46829, 110.42905);

  final MapController _mapController = MapController();

  bool _isLocating = false;
  Position? _userPosition;
  NearestHotelResult? _nearestHotel;
  String? _statusMessage;
  bool _isErrorMessage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _moveMap(_fcsitCenter, 15.0);
      }
    });
  }

  String get _tileUrlTemplate {
    final customUrl = dotenv.env['MAPTILER_URL_TEMPLATE'];
    if (customUrl != null && customUrl.isNotEmpty) {
      return customUrl;
    }
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  List<HotelPin> _parseHotels(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final pins = <HotelPin>[];
    for (final doc in docs) {
      final data = doc.data();
      final lat = (data['latitude'] as num?)?.toDouble();
      final lng = (data['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final name = (data['name'] as String?)?.trim();
      pins.add(
        HotelPin(
          id: doc.id,
          name: (name == null || name.isEmpty) ? 'Hotel (${doc.id})' : name,
          latitude: lat,
          longitude: lng,
        ),
      );
    }
    return pins;
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(2)} km';
    }
    return '${meters.round()} m';
  }

  Future<void> _locateAndFindNearest(List<HotelPin> hotels) async {
    setState(() {
      _isLocating = true;
      _statusMessage = null;
      _isErrorMessage = false;
    });

    try {
      final position = await fetchCurrentLocation();
      final nearest = findNearestHotel(position, hotels);

      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);

      setState(() {
        _userPosition = position;
        _nearestHotel = nearest;
        _isErrorMessage = false;
        _statusMessage = _nearestHotel != null
            ? 'Nearest hotel: ${_nearestHotel!.hotel.name} (${_formatDistance(_nearestHotel!.distanceMeters)} away)'
            : 'Location found, but no hotels with latitude/longitude were found in Firestore.';
      });
    } on LocationLookupException catch (e) {
      setState(() {
        _nearestHotel = null;
        _isErrorMessage = true;
        _statusMessage = e.message;
      });
    } catch (_) {
      setState(() {
        _nearestHotel = null;
        _isErrorMessage = true;
        _statusMessage = 'Unable to get current location right now.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _centerOnFcsit() {
    _moveMap(_fcsitCenter, 15.0);
  }

  void _moveMap(LatLng center, double zoom) {
    final onMoveMap = widget.onMoveMap;
    if (onMoveMap != null) {
      onMoveMap(center, zoom);
    } else {
      _mapController.move(center, zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hotelsStream =
        widget.hotelsStream ??
        FirebaseFirestore.instance
            .collection('hotels')
            .snapshots()
            .map((snapshot) => _parseHotels(snapshot.docs));

    return StreamBuilder<List<HotelPin>>(
      stream: hotelsStream,
      builder: (context, snapshot) {
        final hotels = snapshot.data ?? <HotelPin>[];

        final markers = <Marker>[
          // FCSIT reference marker (1.46829, 110.42905)
          const Marker(
            point: _fcsitCenter,
            width: 80,
            height: 54,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.school, color: Colors.indigo, size: 30),
                Text(
                  'FCSIT',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // Firestore hotel markers
          ...hotels.map(
            (hotel) => Marker(
              point: LatLng(hotel.latitude, hotel.longitude),
              width: 96,
              height: 58,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _isErrorMessage = false;
                    _statusMessage =
                        '${hotel.name} (${hotel.latitude.toStringAsFixed(5)}, ${hotel.longitude.toStringAsFixed(5)})';
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hotel, color: Colors.redAccent, size: 30),
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Current GPS user marker when located
          if (_userPosition != null)
            Marker(
              point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
              width: 44,
              height: 44,
              child: const Icon(
                Icons.my_location,
                color: Colors.blue,
                size: 30,
              ),
            ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hotel Map & Nearby'),
            actions: [
              IconButton(
                tooltip: 'Centre map on FCSIT',
                onPressed: _centerOnFcsit,
                icon: const Icon(Icons.school),
              ),
              IconButton(
                tooltip: 'Locate me and find nearest hotel',
                onPressed: _isLocating
                    ? null
                    : () => _locateAndFindNearest(hotels),
                icon: const Icon(Icons.my_location),
              ),
            ],
          ),
          body: Stack(
            children: [
              FmMap(
                mapController: _mapController,
                urlTemplate: _tileUrlTemplate,
                markers: markers,
              ),
              if (snapshot.connectionState == ConnectionState.waiting &&
                  hotels.isEmpty)
                const Positioned(
                  top: 12,
                  right: 12,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
              if (_statusMessage != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 84,
                  child: Card(
                    color: _isErrorMessage
                        ? Theme.of(context).colorScheme.errorContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(
                            _isErrorMessage
                                ? Icons.location_disabled
                                : Icons.near_me,
                            color: _isErrorMessage
                                ? Theme.of(context).colorScheme.onErrorContainer
                                : Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _isErrorMessage
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.onErrorContainer
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            tooltip: 'Locate me and find nearest hotel',
            onPressed: _isLocating ? null : () => _locateAndFindNearest(hotels),
            icon: _isLocating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(_isLocating ? 'Locating...' : 'Locate Me'),
          ),
        );
      },
    );
  }
}
