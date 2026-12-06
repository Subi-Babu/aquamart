import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../services/location_service.dart';

class PickedAddress {
  const PickedAddress({
    required this.address,
    required this.point,
  });

  final String address;
  final LatLng point;
}

class OsmAddressPickerScreen extends StatefulWidget {
  const OsmAddressPickerScreen({super.key, this.initialPoint});

  final LatLng? initialPoint;

  @override
  State<OsmAddressPickerScreen> createState() => _OsmAddressPickerScreenState();
}

class _OsmAddressPickerScreenState extends State<OsmAddressPickerScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();

  late LatLng _selectedPoint;
  String _resolvedAddress = 'Tap map or search to set delivery pin';
  bool _loadingAddress = false;
  List<LocationSearchResult> _results = [];

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialPoint ?? LocationService.defaultLocation;
    _resolvePoint(_selectedPoint);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _resolvePoint(LatLng point) async {
    setState(() {
      _selectedPoint = point;
      _loadingAddress = true;
    });
    final addr = await LocationService.instance.reverseGeocode(point);
    if (!mounted) return;
    setState(() {
      _resolvedAddress = addr;
      _loadingAddress = false;
    });
  }

  Future<void> _locateMe() async {
    setState(() => _loadingAddress = true);
    final gps = await LocationService.instance.getCurrentLatLng();
    _mapController.move(gps, 15.5);
    await _resolvePoint(gps);
  }

  Future<void> _search(String q) async {
    final res = await LocationService.instance.searchAddress(q);
    if (!mounted) return;
    setState(() => _results = res);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Delivery Location (OSM)'),
        actions: [
          IconButton(
            tooltip: 'Use Current GPS',
            onPressed: _locateMe,
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPoint,
              initialZoom: 14.5,
              onTap: (_, point) {
                setState(() => _results = []);
                _resolvePoint(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: AppConfig.osmTileUrl,
                userAgentPackageName: AppConfig.osmUserAgent,
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedPoint,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.location_pin,
                      color: AppColors.crimson,
                      size: 46,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(14),
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _search,
                    decoration: InputDecoration(
                      hintText: 'Search city, street or landmark...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: () => _search(_searchCtrl.text),
                        icon: const Icon(Icons.arrow_forward),
                      ),
                    ),
                  ),
                ),
                if (_results.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _results.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final item = _results[i];
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.place_outlined),
                          title: Text(
                            item.displayName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            setState(() {
                              _results = [];
                              _resolvedAddress = item.displayName;
                              _selectedPoint = item.point;
                            });
                            _mapController.move(item.point, 15.5);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: Card(
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.map_outlined,
                          color: AppColors.vibrantCyan,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'OpenStreetMap Delivery Pin',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        if (_loadingAddress)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _resolvedAddress,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_selectedPoint.latitude.toStringAsFixed(5)}, ${_selectedPoint.longitude.toStringAsFixed(5)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(
                          PickedAddress(
                            address: _resolvedAddress,
                            point: _selectedPoint,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Confirm Delivery Address'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
