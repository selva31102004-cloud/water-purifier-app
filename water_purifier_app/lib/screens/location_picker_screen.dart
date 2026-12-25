import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

const _appId = 'com.selva.water_purifier_app';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  LatLng? _picked;
  bool _loading = false;

  void _show(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _myLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (mounted) _show('Phone la Location ON pannunga');
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) _show('Location permission venum');
      return;
    }
    final position = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    final point = LatLng(position.latitude, position.longitude);
    setState(() => _picked = point);
    _map.move(point, 16);
  }

  // Coordinates ah address ah maathum (OpenStreetMap Nominatim)
  Future<void> _confirm() async {
    final p = _picked!;
    var address = '${p.latitude}, ${p.longitude}';
    setState(() => _loading = true);
    try {
      final response = await http.get(
        Uri.https('nominatim.openstreetmap.org', '/reverse', {
          'format': 'jsonv2',
          'lat': '${p.latitude}',
          'lon': '${p.longitude}',
        }),
        headers: {'User-Agent': _appId},
      );
      if (response.statusCode == 200) {
        address = jsonDecode(response.body)['display_name'] ?? address;
      }
    } catch (e) {
      debugPrint('Address error: $e');
    }
    if (mounted) Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select location')),
      floatingActionButton: FloatingActionButton(
        onPressed: _myLocation,
        child: const Icon(Icons.my_location),
      ),
      body: FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: const LatLng(13.0827, 80.2707), // Chennai
          initialZoom: 12,
          onTap: (_, point) => setState(() => _picked = point),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: _appId,
          ),
          if (_picked != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: _picked!,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_pin,
                      color: Colors.red, size: 40),
                ),
              ],
            ),
          const SimpleAttributionWidget(
            source: Text('OpenStreetMap contributors'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: _picked == null || _loading ? null : _confirm,
            child: Text(_loading ? 'Please wait...' : 'Use this location'),
          ),
        ),
      ),
    );
  }
}
