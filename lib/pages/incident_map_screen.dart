import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../api/api_service.dart';
import '../api/models/response_models.dart';
import 'incident_detail_screen.dart';

// Status color map — matches reference image
const _statusColors = {
  'submitted': Color(0xFFEF4444), // red
  'validated': Color(0xFF9B7EDE), // purple
  'completed': Color(0xFF34C759), // green
  'cancelled': Color(0xFF8E8E93), // grey
  'in progress': Color(0xFFF54E00), // orange (primary)
  'inprogress': Color(0xFFF54E00),
};

const _statusLabels = [
  ('Submitted', Color(0xFFEF4444)),
  ('Validated', Color(0xFF9B7EDE)),
  ('Completed', Color(0xFF34C759)),
  ('Cancelled', Color(0xFF8E8E93)),
  ('In Progress', Color(0xFFF54E00)),
];

Color _statusColor(String? s) =>
    _statusColors[s?.toLowerCase()] ?? const Color(0xFF8E8E93);

/// Parse a hex color string like "#9C27B0" to a Flutter Color.
Color _hexColor(String? hex, {Color fallback = const Color(0xFF8E8E93)}) {
  if (hex == null || hex.isEmpty) return fallback;
  final cleaned = hex.replaceAll('#', '');
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}

class IncidentMapScreen extends StatefulWidget {
  const IncidentMapScreen({Key? key}) : super(key: key);

  @override
  State<IncidentMapScreen> createState() => _IncidentMapScreenState();
}

class _IncidentMapScreenState extends State<IncidentMapScreen> {
  final ApiService _apiService = ApiService();
  final MapController _mapController = MapController();

  List<IncidentMapItem> _incidentsOnMap = [];
  List<RecentIncidentItem> _recentIncidents = [];
  IncidentStatusCounts _statusCounts = IncidentStatusCounts();

  IncidentMapItem? _selectedMapIncident;
  bool _isLoading = true;
  String? _errorMessage;
  double _zoomLevel = 5.0;
  LatLng? _initialCenter;

  // UI state
  bool _isSatelliteMode = false;
  bool _legendExpanded = false;
  bool _panelExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // ─── Data ────────────────────────────────────────────────────────────────────

  Future<void> _loadMapData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final response = await _apiService.getIncidentMapData();
      if (response.success && response.data != null) {
        final data = response.data!;
        setState(() {
          _incidentsOnMap = data.incidentsOnMap;
          _recentIncidents = data.recentIncidents;
          _statusCounts = data.statusCounts;
          _isLoading = false;
        });
        _setInitialCamera();
      } else {
        setState(() {
          _errorMessage = response.error ?? 'Failed to load incident map data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading map data: $e';
        _isLoading = false;
      });
    }
  }

  void _setInitialCamera() {
    for (final inc in _incidentsOnMap) {
      if (inc.lat != null && inc.lon != null) {
        setState(() {
          _initialCenter = LatLng(inc.lat!, inc.lon!);
        });
        return;
      }
    }
    setState(() => _initialCenter = const LatLng(37.5, -119.5));
  }

  void _selectMapIncident(IncidentMapItem inc) {
    setState(() => _selectedMapIncident = inc);
    if (inc.lat != null && inc.lon != null) {
      _mapController.move(LatLng(inc.lat!, inc.lon!), 12.0);
      setState(() => _zoomLevel = 12.0);
    }
  }

  void _selectRecentIncident(RecentIncidentItem inc) {
    if (inc.lat != null && inc.lon != null) {
      _mapController.move(LatLng(inc.lat!, inc.lon!), 12.0);
      setState(() => _zoomLevel = 12.0);
    }
    // Highlight matching map incident
    final match = _incidentsOnMap
        .where((m) => m.incidentid == inc.incidentId)
        .firstOrNull;
    if (match != null) setState(() => _selectedMapIncident = match);
  }

  void _openIncidentDetail(RecentIncidentItem inc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => IncidentDetailScreen(
          incident: {
            'incidentId': inc.incidentId ?? '',
            'status': inc.incidentstatus ?? '',
            'phase': '',
            'progress': '0%',
            'eventType': inc.eventtype ?? '',
            'source': '',
            'assetType': inc.assettype ?? '',
            'description': inc.description ?? '',
            'intersection': inc.intersection ?? '',
            'location': inc.lat != null && inc.lon != null,
            'esIndicators': 'No',
            'dateTime': '',
            'lat': inc.lat,
            'lon': inc.lon,
            'severity': inc.severity ?? '',
            'perimeter': inc.perimeter ?? '',
            'incidentloc': inc.incidentloc ?? '',
            'incidentstatusColor': inc.incidentstatusColor ?? '',
          },
        ),
      ),
    );
  }

  // ─── Zoom ────────────────────────────────────────────────────────────────────

  void _zoomIn() {
    setState(() => _zoomLevel = (_zoomLevel + 1).clamp(1.0, 20.0));
    _mapController.move(_mapController.camera.center, _zoomLevel);
  }

  void _zoomOut() {
    setState(() => _zoomLevel = (_zoomLevel - 1).clamp(1.0, 20.0));
    _mapController.move(_mapController.camera.center, _zoomLevel);
  }

  // ─── Tile URL ────────────────────────────────────────────────────────────────

  String get _tileUrl => _isSatelliteMode
      ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ─── Markers ─────────────────────────────────────────────────────────────────

  List<Marker> _buildMarkers() {
    return _incidentsOnMap
        .where((i) => i.lat != null && i.lon != null)
        .map((inc) {
          final isSelected = _selectedMapIncident?.incidentid == inc.incidentid;
          // Use color from API if available, else fall back to status color
          final color = inc.color != null && inc.color!.isNotEmpty
              ? _hexColor(inc.color)
              : _statusColor(inc.incidentStatus);

          return Marker(
            point: LatLng(inc.lat!, inc.lon!),
            width: 36,
            height: 44,
            child: GestureDetector(
              onTap: () => _selectMapIncident(inc),
              child: _PinMarker(color: color, isSelected: isSelected),
            ),
          );
        })
        .toList();
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primary)),
      );
    }
    if (_errorMessage != null) return _buildErrorScaffold();

    return Scaffold(
      body: Stack(
        children: [
          // ── Full-screen map ──
          _buildMap(),

          // ── Top bar: Street/Satellite toggle ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: Center(child: _buildMapModeToggle()),
          ),

          // ── Status Legend (top-left, collapsible) ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 50,
            left: 12,
            child: _buildLegendPanel(),
          ),

          // ── Zoom controls (right side) ──
          Positioned(
            right: 12,
            top: MediaQuery.of(context).padding.top + 10,
            child: _buildZoomControls(),
          ),

          // ── Selected incident detail popup ──
          if (_selectedMapIncident != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 50,
              right: 12,
              child: _buildSelectedIncidentCard(_selectedMapIncident!),
            ),

          // ── Bottom: Recent Incidents panel ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildIncidentPanel(),
          ),
        ],
      ),
    );
  }

  // ─── Map ─────────────────────────────────────────────────────────────────────

  Widget _buildMap() {
    if (_initialCenter == null) {
      return Container(color: const Color(0xFFE8E8E8));
    }
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _initialCenter!,
        initialZoom: _zoomLevel,
        minZoom: 1.0,
        maxZoom: 20.0,
        onTap: (_, __) => setState(() => _selectedMapIncident = null),
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: 'com.tarrance.eztrackrental',
          maxZoom: 19,
        ),
        MarkerLayer(markers: _buildMarkers()),
      ],
    );
  }

  // ─── Street / Satellite toggle ───────────────────────────────────────────────

  Widget _buildMapModeToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleBtn(
            label: 'Street',
            icon: Icons.map_outlined,
            active: !_isSatelliteMode,
            onTap: () => setState(() => _isSatelliteMode = false),
          ),
          _toggleBtn(
            label: 'Satellite',
            icon: Icons.satellite_alt,
            active: _isSatelliteMode,
            onTap: () => setState(() => _isSatelliteMode = true),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: active ? Colors.white : lightGray),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Legend panel ────────────────────────────────────────────────────────────

  Widget _buildLegendPanel() {
    // Build count map from statusCounts API data
    final counts = {
      'submitted': _statusCounts.submitted,
      'validated': _statusCounts.validated,
      'completed': _statusCounts.completed,
      'cancelled': _statusCounts.cancelled,
      'in progress': 0,
    };

    return Container(
      constraints: const BoxConstraints(maxWidth: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row
          GestureDetector(
            onTap: () => setState(() => _legendExpanded = !_legendExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.layers_outlined, size: 14, color: primary),
                  const SizedBox(width: 6),
                  const Text(
                    'Status Legend',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _legendExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 16,
                    color: lightGray,
                  ),
                ],
              ),
            ),
          ),
          if (_legendExpanded)
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: _statusLabels.map((entry) {
                  final count = counts[entry.$1.toLowerCase()] ?? 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: entry.$2,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          entry.$1,
                          style: const TextStyle(
                            fontSize: 11,
                            color: bodyTextColor,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '($count)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: lightGray,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Selected incident card ───────────────────────────────────────────────────

  Widget _buildSelectedIncidentCard(IncidentMapItem inc) {
    final color = inc.color != null && inc.color!.isNotEmpty
        ? _hexColor(inc.color)
        : _statusColor(inc.incidentStatus);

    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    inc.incidentid ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedMapIncident = null),
                  child: const Icon(Icons.close, size: 14, color: lightGray),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (inc.incidentloc != null && inc.incidentloc!.isNotEmpty)
                  _cardRow(Icons.location_on_outlined, inc.incidentloc!),
                if (inc.eventtype != null && inc.eventtype!.isNotEmpty)
                  _cardRow(Icons.warning_amber_outlined, inc.eventtype!),
                if (inc.callername != null && inc.callername!.isNotEmpty)
                  _cardRow(Icons.person_outline, inc.callername!),
                if (inc.callerphone != null && inc.callerphone!.isNotEmpty)
                  _cardRow(Icons.phone_outlined, inc.callerphone!),
                if (inc.severity != null && inc.severity!.isNotEmpty)
                  _cardRow(Icons.bar_chart, 'Severity: ${inc.severity!}'),
                if (inc.perimeter != null && inc.perimeter!.isNotEmpty)
                  _cardRow(Icons.radio_button_unchecked, 'Perimeter: ${inc.perimeter!}'),
                if (inc.description != null && inc.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    inc.description!,
                    style: const TextStyle(
                      fontSize: 10,
                      color: bodyTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 11, color: lightGray),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: bodyTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Zoom controls ───────────────────────────────────────────────────────────

  Widget _buildZoomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _zoomBtn(icon: Icons.add, onTap: _zoomIn),
          Container(height: 1, color: const Color(0xFFE5E5EA)),
          _zoomBtn(icon: Icons.remove, onTap: _zoomOut),
        ],
      ),
    );
  }

  Widget _zoomBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        child: Icon(icon, size: 20, color: primary),
      ),
    );
  }

  // ─── Incident panel (bottom) ─────────────────────────────────────────────────

  Widget _buildIncidentPanel() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD1D1D6),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Panel header
          GestureDetector(
            onTap: () => setState(() => _panelExpanded = !_panelExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    'Recent Incidents',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_recentIncidents.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _panelExpanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_up,
                    size: 20,
                    color: lightGray,
                  ),
                ],
              ),
            ),
          ),
          // Incident list
          if (_panelExpanded)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.32,
              ),
              child: _recentIncidents.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No recent incidents',
                        style: TextStyle(
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(
                        left: 12,
                        right: 12,
                        bottom: 16,
                      ),
                      itemCount: _recentIncidents.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final inc = _recentIncidents[index];
                        final isSelected =
                            _selectedMapIncident?.incidentid == inc.incidentId;
                        final color = _hexColor(
                          inc.incidentstatusColor,
                          fallback: _statusColor(inc.incidentstatus),
                        );

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              _selectRecentIncident(inc);
                              _openIncidentDetail(inc);
                            },
                            borderRadius: BorderRadius.circular(10),
                            splashColor: primary.withOpacity(0.06),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primary.withOpacity(0.04)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? primary.withOpacity(0.3)
                                      : const Color(0xFFEEEEF0),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Left color bar
                                  Container(
                                    width: 4,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Content
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              inc.incidentId ?? '',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: mainTextColor,
                                                fontFamily:
                                                    'BricolageGrotesque',
                                              ),
                                            ),
                                            if (inc.severity != null &&
                                                inc.severity!.isNotEmpty) ...[
                                              const SizedBox(width: 6),
                                              _SeverityBadge(
                                                  severity: inc.severity!),
                                            ],
                                            const Spacer(),
                                            if (inc.incidentstatus != null &&
                                                inc.incidentstatus!
                                                    .isNotEmpty)
                                              _StatusChip(
                                                label: inc.incidentstatus!,
                                                color: color,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        if (inc.incidentloc != null &&
                                            inc.incidentloc!.isNotEmpty)
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.location_on_outlined,
                                                size: 12,
                                                color: lightGray,
                                              ),
                                              const SizedBox(width: 3),
                                              Expanded(
                                                child: Text(
                                                  inc.incidentloc!,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: lightTextColor,
                                                    fontFamily:
                                                        'BricolageGrotesque',
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        if (inc.eventtype != null &&
                                            inc.eventtype!.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            inc.eventtype!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: bodyTextColor,
                                              fontFamily:
                                                  'BricolageGrotesque',
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: lightGray,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          // Safe area bottom padding
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  // ─── Error scaffold ──────────────────────────────────────────────────────────

  Widget _buildErrorScaffold() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontFamily: 'BricolageGrotesque',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadMapData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Severity badge ───────────────────────────────────────────────────────────

class _SeverityBadge extends StatelessWidget {
  final String severity;
  const _SeverityBadge({required this.severity});

  Color get _color {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'moderate':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFF34C759);
      default:
        return const Color(0xFF8E8E93);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        severity,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: _color,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }
}

// ─── Status chip ─────────────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: color,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }
}

// ─── Custom teardrop pin marker ───────────────────────────────────────────────

class _PinMarker extends StatelessWidget {
  final Color color;
  final bool isSelected;

  const _PinMarker({required this.color, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circle head
        Container(
          width: isSelected ? 32 : 26,
          height: isSelected ? 32 : 26,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.45),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 14,
            ),
          ),
        ),
        // Tail
        CustomPaint(
          size: const Size(10, 8),
          painter: _PinTailPainter(color: color),
        ),
      ],
    );
  }
}

class _PinTailPainter extends CustomPainter {
  final Color color;
  const _PinTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PinTailPainter old) => old.color != color;
}
