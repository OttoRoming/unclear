import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MarkerMap extends StatelessWidget {
  const MarkerMap({super.key, required this.position});
  final LatLng position;

  @override
  // https://docs.fleaflet.dev/
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FlutterMap(
      options: MapOptions(initialCenter: position, initialZoom: 14, minZoom: 5),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'ng.romi.unclear',
          tileProvider: NetworkTileProvider(abortObsoleteRequests: false),
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: position,
              alignment: Alignment.topCenter,
              width: 48,
              height: 48,
              child: Icon(
                Icons.location_pin,
                color: theme.colorScheme.onSecondary,
                size: 48,
              ),
            ),
          ],
        ),
        ExpandableAttributionLayer(
          // Include a stylish prebuilt attribution widget that meets all requirments
          expandedBuilder: (context) {
            return const Text("© OpenStreetMap contributors");
          },
        ),
      ],
    );
  }
}
