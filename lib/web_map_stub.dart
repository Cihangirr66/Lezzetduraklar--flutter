import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

Widget buildEmbeddedMap({
  required String url,
  required double latitude,
  required double longitude,
  required List<({double latitude, double longitude, String label})> markers,
  required BorderRadius borderRadius,
  double height = 280,
}) {
  return ClipRRect(
    borderRadius: borderRadius,
    child: SizedBox(
      height: height,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(latitude, longitude),
          initialZoom: 13.5,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.lezzet_duraklari_flutter',
          ),
          MarkerLayer(
            markers: [
              for (final marker in markers)
                Marker(
                  point: LatLng(marker.latitude, marker.longitude),
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: Tooltip(
                    message: marker.label,
                    child: const Icon(
                      Icons.location_pin,
                      color: Color(0xFFE8600A),
                      size: 42,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SimpleAttributionWidget(
            source: const Text('OpenStreetMap contributors'),
            backgroundColor: Colors.white70,
            onTap: () => launchUrl(
              Uri.parse('https://www.openstreetmap.org/copyright'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
    ),
  );
}
