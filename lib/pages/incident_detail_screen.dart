import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:eztrak_training_platform/widgets/common_app_bar.dart';
import 'package:eztrak_training_platform/widgets/incident_edit_modals.dart';

const _mobileBreakpoint = 600.0;

class IncidentDetailScreen extends StatefulWidget {
  final Map<String, dynamic> incident;

  const IncidentDetailScreen({
    Key? key,
    required this.incident,
  }) : super(key: key);

  @override
  State<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends State<IncidentDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  final List<_TabInfo> _tabs = const [
    _TabInfo('Map', Icons.map_outlined),
    _TabInfo('Overview', Icons.description_outlined),
    _TabInfo('Validation', Icons.verified_user_outlined),
    _TabInfo('Personnel', Icons.people_outlined),
    _TabInfo('Assessment', Icons.assignment_outlined),
    _TabInfo('Repair', Icons.build_outlined),
    _TabInfo('Restoration', Icons.refresh_outlined),
    _TabInfo('Closeout', Icons.access_time_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (mounted && _currentTabIndex != _tabController.index) {
        setState(() => _currentTabIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _isMobile => MediaQuery.of(context).size.width < _mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: CommonAppBar(
        showBackButton: true,
        greeting: 'Incident',
        userName: widget.incident['incidentId']?.toString().isNotEmpty == true
            ? widget.incident['incidentId'].toString()
            : (widget.incident['eventType']?.toString().isNotEmpty == true
                ? widget.incident['eventType'].toString()
                : 'Incident Details'),
      ),
      body: SafeArea(
        child: Column(
        children: [
          _buildTopNav(),
          Expanded(
            child: _isMobile
                ? _buildMobileContent()
                : TabBarView(
                    controller: _tabController,
                    children: _buildTabViews(),
                  ),
          ),
        ],
      ),
      )
    );
  }

  Widget _buildTopNav() {
    return Container(
      color: white,
      padding: EdgeInsets.symmetric(
        horizontal: _isMobile ? 16 : 20,
        vertical: _isMobile ? 14 : 12,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _isMobile
                    ? _buildMobileTabSelector()
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _tabs.asMap().entries.map((entry) {
                            final i = entry.key;
                            final tab = entry.value;
                            final isActive = _currentTabIndex == i;
                            return _buildTabButton(tab, i, isActive);
                          }).toList(),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.pie_chart_outline, size: _isMobile ? 18 : 20, color: lightGray),
                    const SizedBox(width: 6),
                    Text(
                      '0%',
                      style: TextStyle(
                        fontSize: _isMobile ? 12 : 13,
                        fontWeight: FontWeight.w600,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTabSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _currentTabIndex,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: primary, size: 24),
          items: _tabs.asMap().entries.map((entry) {
            return DropdownMenuItem(
              value: entry.key,
              child: Row(
                children: [
                  Icon(entry.value.icon, size: 20, color: primary),
                  const SizedBox(width: 10),
                  Text(
                    entry.value.label,
                    style: TextStyle(
                      fontSize: 15,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() => _currentTabIndex = v);
              _tabController.animateTo(v);
            }
          },
        ),
      ),
    );
  }

  Widget _buildTabButton(_TabInfo tab, int index, bool isActive) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() => _currentTabIndex = index);
          _tabController.animateTo(index);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? primary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                tab.icon,
                size: 20,
                color: isActive ? primary : lightGray,
              ),
              const SizedBox(width: 8),
              Text(
                tab.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? primary : lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileContent() {
    return IndexedStack(
      index: _currentTabIndex,
      children: _buildTabViews(),
    );
  }

  List<Widget> _buildTabViews() {
    return [
      _MapTabView(incident: widget.incident, isMobile: _isMobile),
      _OverviewTabView(incident: widget.incident, isMobile: _isMobile),
      _ValidationTabView(incident: widget.incident, isMobile: _isMobile),
      _PersonnelTabView(incident: widget.incident, isMobile: _isMobile),
      _AssessmentTabView(incident: widget.incident, isMobile: _isMobile),
      _RepairTabView(incident: widget.incident, isMobile: _isMobile),
      _RestorationTabView(incident: widget.incident, isMobile: _isMobile),
      _CloseoutTabView(incident: widget.incident, isMobile: _isMobile),
    ];
  }
}

class _TabInfo {
  final String label;
  final IconData icon;
  const _TabInfo(this.label, this.icon);
}

class _MapTabView extends StatefulWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;

  const _MapTabView({required this.incident, required this.isMobile});

  @override
  State<_MapTabView> createState() => _MapTabViewState();
}

class _MapTabViewState extends State<_MapTabView> {
  bool _isSatellite = false;
  // Notes panel collapsed by default
  bool _notesExpanded = false;
  final TextEditingController _noteController = TextEditingController();
  final MapController _mapController = MapController();

  // Mock notes list — in production these would come from the API
  final List<_MapNote> _notes = const [
    _MapNote(text: 'terststr', author: 'admin@eztrak.com', date: '02-08-2026 06:52'),
    _MapNote(text: 'werwerwraewsrt', author: 'admin@eztrak.com', date: '02-08-2026 06:52'),
    _MapNote(text: 'erteewtew', author: 'admin@eztrak.com', date: '02-08-2026 06:52'),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  double? get _lat {
    final v = widget.incident['lat'];
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '');
  }

  double? get _lon {
    final v = widget.incident['lon'];
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '');
  }

  double _perimeterToMetres(String? perimeter) {
    if (perimeter == null || perimeter.isEmpty) return 0;
    final lower = perimeter.toLowerCase();
    final n = double.tryParse(lower.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
    if (lower.contains('mile')) return n * 1609.34;
    if (lower.contains('km')) return n * 1000;
    return n;
  }

  String get _tileUrl => _isSatellite
      ? 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'
      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ─── Map widget ──────────────────────────────────────────────────────────────

  Widget _buildMapWidget() {
    final lat = _lat;
    final lon = _lon;
    final hasLocation = lat != null && lon != null;
    final perimeterM = _perimeterToMetres(widget.incident['perimeter'] as String?);

    if (!hasLocation) {
      return Container(
        color: const Color(0xFFE8E8E8),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_off_outlined, size: 48, color: lightGray),
              const SizedBox(height: 8),
              Text(
                'No location data',
                style: TextStyle(fontSize: 14, color: lightGray, fontFamily: 'BricolageGrotesque'),
              ),
            ],
          ),
        ),
      );
    }

    final center = LatLng(lat, lon);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: perimeterM > 0 ? 11.0 : 13.0,
        minZoom: 2,
        maxZoom: 20,
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: 'com.tarrance.eztrackrental',
          maxZoom: 19,
        ),
        if (perimeterM > 0)
          CircleLayer(
            circles: [
              CircleMarker(
                point: center,
                radius: perimeterM,
                useRadiusInMeter: true,
                color: primary.withOpacity(0.12),
                borderColor: primary.withOpacity(0.45),
                borderStrokeWidth: 2,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: center,
              width: 36,
              height: 44,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.location_on, color: Colors.white, size: 16),
                    ),
                  ),
                  CustomPaint(
                    size: const Size(10, 8),
                    painter: _PinTailPainter(color: primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Toggle button (Street / Satellite) ──────────────────────────────────────

  Widget _toggleBtn(String label, IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: active ? Colors.white : lightGray),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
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

  // ─── Zoom button ─────────────────────────────────────────────────────────────

  Widget _zoomBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: primary),
      ),
    );
  }

  // ─── Notes panel (overlaid on map, collapsible) ───────────────────────────────

  Widget _buildNotesPanel() {
    return Container(
      width: widget.isMobile ? null : 300,
      constraints: widget.isMobile
          ? const BoxConstraints(maxWidth: 300)
          : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header — tap to expand/collapse
          GestureDetector(
            onTap: () => setState(() => _notesExpanded = !_notesExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(10),
                  topRight: const Radius.circular(10),
                  bottomLeft: Radius.circular(_notesExpanded ? 0 : 10),
                  bottomRight: Radius.circular(_notesExpanded ? 0 : 10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 16, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    'Map Notes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _notesExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: lightGray,
                  ),
                ],
              ),
            ),
          ),
          // Expanded body
          if (_notesExpanded) ...[
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            // Existing notes list
            if (_notes.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: _notes.length,
                  separatorBuilder: (_, __) =>
                      Container(height: 1, color: const Color(0xFFF5F5F5)),
                  itemBuilder: (context, i) {
                    final note = _notes[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left orange accent bar
                          Container(
                            width: 3,
                            height: 40,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        note.text,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: mainTextColor,
                                          fontFamily: 'BricolageGrotesque',
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      note.date,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: lightGray,
                                        fontFamily: 'BricolageGrotesque',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  note.author,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: lightGray,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            // Add note input
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: TextField(
                controller: _noteController,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  hintText: 'Add new note...',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: lightGray,
                    fontFamily: 'BricolageGrotesque',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: SizedBox(
                width: double.infinity,
                child: Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {
                      // TODO: submit note
                      _noteController.clear();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.send, size: 14, color: white),
                          const SizedBox(width: 6),
                          Text(
                            'Add Note',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Full map + overlays ──────────────────────────────────────────────────────

  Widget _buildMapWithOverlays() {
    return Stack(
      children: [
        // Full map
        Positioned.fill(child: _buildMapWidget()),

        // Zoom controls — top left
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _zoomBtn(Icons.add, () {
                  final z = (_mapController.camera.zoom + 1).clamp(2.0, 20.0);
                  _mapController.move(_mapController.camera.center, z);
                }),
                Container(height: 1, color: const Color(0xFFE5E5EA)),
                _zoomBtn(Icons.remove, () {
                  final z = (_mapController.camera.zoom - 1).clamp(2.0, 20.0);
                  _mapController.move(_mapController.camera.center, z);
                }),
              ],
            ),
          ),
        ),

        // Street / Satellite toggle — top center
        Positioned(
          top: 12,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _toggleBtn('Street', Icons.map_outlined, !_isSatellite,
                      () => setState(() => _isSatellite = false)),
                  _toggleBtn('Satellite', Icons.satellite_alt, _isSatellite,
                      () => setState(() => _isSatellite = true)),
                ],
              ),
            ),
          ),
        ),

        // Notes panel — top right, overlaid on map
        Positioned(
          top: 50,
          right: 12,
          child: _buildNotesPanel(),
        ),

        // Incident ID + perimeter badge — bottom left
        Positioned(
          bottom: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on, size: 14, color: primary),
                const SizedBox(width: 4),
                Text(
                  widget.incident['incidentId']?.toString().isNotEmpty == true
                      ? widget.incident['incidentId'].toString()
                      : 'Map View',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                if ((widget.incident['perimeter'] as String?)?.isNotEmpty == true) ...[
                  const SizedBox(width: 6),
                  Text(
                    '• ${widget.incident['perimeter']}',
                    style: TextStyle(
                      fontSize: 11,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Both mobile and desktop: full-screen map with overlaid notes panel
    return Container(
      margin: EdgeInsets.all(widget.isMobile ? 0 : 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.isMobile ? 0 : 8),
        child: _buildMapWithOverlays(),
      ),
    );
  }
}

// Simple note data class
class _MapNote {
  final String text;
  final String author;
  final String date;
  const _MapNote({required this.text, required this.author, required this.date});
}

// Reuse pin tail painter from incident_map_screen logic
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


class _OverviewTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;

  const _OverviewTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoCard(context, 'Caller Information', Icons.info_outline, [
                  _InfoRow('Caller Name:', 'test 1'),
                  _InfoRow('Primary contact:', '122-223-3333'),
                  _InfoRow('Caller Address:', 'Texas, USA'),
                  _InfoRow('Call Time:', 'Oct 20, 2025 10:14 AM'),
                ]),
                const SizedBox(height: 12),
                _buildInfoCard(context, 'Incident Location', Icons.location_on, [
                  _InfoRow('Address:', 'Texas, USA', action: 'View on Map'),
                  _InfoRow('Nearest Intersection:', 'Texas'),
                  _InfoRow('Affected Assets:', '', tags: ['Pipeline', 'Meter']),
                ]),
                const SizedBox(height: 12),
                _buildInfoCard(context, 'Incident Details', Icons.help_outline, [
                  _InfoRow('Event Type:', 'Gas Leak, Fire / Explosion'),
                  _InfoRow('Reported Severity:', ''),
                  _InfoRow('Current Status:', 'Validated', status: 'Validated'),
                  _InfoRow('Description:', 'Texas desc', multiline: true),
                ], onEdit: () => EditIncidentDetailsModal.show(context)),
                const SizedBox(height: 12),
                _buildSafetyAssessmentCard(),
                const SizedBox(height: 12),
                _buildInfoCard(context, 'Supporting Information', Icons.info_outline, [
                  _InfoRow('Notes:', 'Texas rep', multiline: true),
                ]),
                const SizedBox(height: 12),
                _buildInfoCard(context, 'Photos (0)', Icons.photo_outlined, []),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildInfoCard(context, 'Caller Information', Icons.info_outline, [
                        _InfoRow('Caller Name:', 'test 1'),
                        _InfoRow('Primary contact:', '122-223-3333'),
                        _InfoRow('Caller Address:', 'Texas, USA'),
                        _InfoRow('Call Time:', 'Oct 20, 2025 10:14 AM'),
                      ]),
                      const SizedBox(height: 12),
                      _buildInfoCard(context, 'Incident Location', Icons.location_on, [
                        _InfoRow('Address:', 'Texas, USA', action: 'View on Map'),
                        _InfoRow('Nearest Intersection:', 'Texas'),
                        _InfoRow('Affected Assets:', '', tags: ['Pipeline', 'Meter']),
                      ]),
                      const SizedBox(height: 12),
                      _buildInfoCard(context, 'Incident Details', Icons.help_outline, [
                        _InfoRow('Event Type:', 'Gas Leak, Fire / Explosion'),
                        _InfoRow('Reported Severity:', ''),
                        _InfoRow('Current Status:', 'Validated', status: 'Validated'),
                        _InfoRow('Description:', 'Texas desc', multiline: true),
                      ], onEdit: () => EditIncidentDetailsModal.show(context)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _buildSafetyAssessmentCard(),
                      const SizedBox(height: 12),
                      _buildInfoCard(context, 'Supporting Information', Icons.info_outline, [
                        _InfoRow('Notes:', 'Texas rep', multiline: true),
                      ]),
                      const SizedBox(height: 12),
                      _buildInfoCard(context, 'Photos (0)', Icons.photo_outlined, []),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, IconData icon, List<_InfoRow> rows, {VoidCallback? onEdit}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ),
              if (onEdit != null)
                InkWell(
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    child: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 12,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                )
              else
                Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: row.build(),
              )),
        ],
      ),
    );
  }

  Widget _buildSafetyAssessmentCard() {
    final assessments = [
      ('Gas Odor Present', 'No'),
      ('Hissing Sound', 'No'),
      ('Visible Damage/Fire', 'Yes'),
      ('People Injured', 'Yes'),
      ('Evacuation Required', 'No'),
      ('Water Present', 'No'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, size: 18, color: primary),
              const SizedBox(width: 8),
              Text(
                'Safety Assessment',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: assessments.map((a) {
              final isYes = a.$2 == 'Yes';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isYes
                      ? const Color(0xFFFFE5E5)
                      : const Color(0xFFE5F5E5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.$1,
                      style: TextStyle(
                        fontSize: 12,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.$2,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isYes ? Colors.red : Colors.green,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  final String? action;
  final List<String>? tags;
  final String? status;
  final bool multiline;

  _InfoRow(
    this.label,
    this.value, {
    this.action,
    this.tags,
    this.status,
    this.multiline = false,
  });

  Widget build() {
    if (tags != null && tags!.isNotEmpty) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: tags!.map((tag) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: blue.withOpacity(0.3)),
            ),
            child: Text(
              tag,
              style: TextStyle(
                fontSize: 12,
                color: blue,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          );
        }).toList(),
      );
    }
    return Row(
      crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ),
        Expanded(
          child: status != null
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9B7EDE).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF9B7EDE),
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                )
              : Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                  maxLines: multiline ? null : 1,
                  overflow: multiline ? null : TextOverflow.ellipsis,
                ),
        ),
        if (action != null)
          TextButton.icon(
            onPressed: () {},
            icon: Icon(Icons.warning_amber, size: 14, color: primary),
            label: Text(
              action!,
              style: TextStyle(
                fontSize: 12,
                color: primary,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
      ],
    );
  }
}

class _ValidationTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _ValidationTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCard(context, 'Incident Details', Icons.info_outline, [
                  _InfoRow('Severity Level:', 'High'),
                  _InfoRow('Discovery Perimeter:', '2'),
                  _InfoRow('ICP Location:', ''),
                ], onEdit: () => EditIncidentDetailsModal.show(context)),
                const SizedBox(height: 12),
                _buildCard(context, 'Assigned Roles', Icons.people_outlined, [
                  _InfoRow('Incident Commander:', 'Smith John'),
                  _InfoRow('Field Env. Rep (FER):', 'Turner Jim'),
                  _InfoRow('GEC Coordinator:', 'Smith John'),
                  _InfoRow('Engineering Lead:', 'Dsouza Berry'),
                ], onEdit: () => EditAssignedRolesModal.show(context)),
                const SizedBox(height: 12),
                _buildCard(context, 'Validation Gates', Icons.verified_user_outlined, [
                  _InfoRow('Containment Acknowledgment:', 'FER Signed'),
                  _InfoRow('Exception Request:', 'No'),
                  _InfoRow('Independent Inspection Required:', 'Yes'),
                  _InfoRow('Regulatory Notification:', 'CPOC,EPA'),
                ], onEdit: () => EditValidationGatesModal.show(context)),
                const SizedBox(height: 12),
                _buildNotesCard(),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _buildCard(context, 'Incident Details', Icons.info_outline, [
                        _InfoRow('Severity Level:', 'High'),
                        _InfoRow('Discovery Perimeter:', '2'),
                        _InfoRow('ICP Location:', ''),
                      ], onEdit: () => EditIncidentDetailsModal.show(context)),
                      const SizedBox(height: 12),
                      _buildCard(context, 'Assigned Roles', Icons.people_outlined, [
                        _InfoRow('Incident Commander:', 'Smith John'),
                        _InfoRow('Field Env. Rep (FER):', 'Turner Jim'),
                        _InfoRow('GEC Coordinator:', 'Smith John'),
                        _InfoRow('Engineering Lead:', 'Dsouza Berry'),
                      ], onEdit: () => EditAssignedRolesModal.show(context)),
                      const SizedBox(height: 12),
                      _buildCard(context, 'Validation Gates', Icons.verified_user_outlined, [
                        _InfoRow('Containment Acknowledgment:', 'FER Signed'),
                        _InfoRow('Exception Request:', 'No'),
                        _InfoRow('Independent Inspection Required:', 'Yes'),
                        _InfoRow('Regulatory Notification:', 'CPOC,EPA'),
                      ], onEdit: () => EditValidationGatesModal.show(context)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildNotesCard()),
              ],
            ),
    );
  }

  Widget _buildCard(BuildContext context, String title, IconData icon, List<_InfoRow> rows, {VoidCallback? onEdit}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ),
              if (onEdit != null)
                InkWell(
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    child: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 12,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                )
              else
                Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 12,
                    color: primary,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: row.build(),
              )),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note_outlined, size: 18, color: primary),
              const SizedBox(width: 8),
              Text(
                'Validation Notes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: isMobile ? 200 : 400,
            child: TextField(
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                hintText: 'Add new note...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: const Color(0xFFE5E5EA)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: const Color(0xFFE5E5EA)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: primary, width: 2),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              style: TextStyle(
                fontSize: 13,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonnelTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _PersonnelTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 16),
          _buildPersonnelList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final stats = [
      {'label': 'Onsite Now', 'value': '2', 'color': green},
      {'label': 'Checked Out Today', 'value': '0', 'color': lightGray},
      {'label': 'Total Hours (Today)', 'value': '0', 'color': blue},
      {'label': 'Avg Hours / Worker', 'value': '0', 'color': yellow},
    ];
    return isMobile
        ? Column(
            children: stats.map((stat) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat['label'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stat['value'] as String,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        : Row(
            children: stats.map((stat) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: stat == stats.last ? 0 : 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stat['label'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stat['value'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: mainTextColor,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }

  Widget _buildPersonnelList() {
    final personnel = [
      {'name': 'John Smith', 'role': 'Engineering', 'company': 'EZTRAK', 'type': 'Employee', 'shift': '', 'timeIn': '', 'hours': '', 'supervisor': 'Select'},
      {'name': 'John Smith', 'role': 'Engineering', 'company': 'EZTRAK', 'type': 'Employee', 'shift': 'Day Shift', 'timeIn': '', 'hours': '', 'supervisor': 'Select'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.people_outlined, size: 18, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Currently Onsite (Live)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          if (isMobile)
            ...personnel.map((person) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person['name'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${person['role']} • ${person['company']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    if ((person['shift'] as String).isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Shift: ${person['shift']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: mainTextColor,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                columnSpacing: 20,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Role')),
                  DataColumn(label: Text('Company')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Shift')),
                  DataColumn(label: Text('Time In')),
                  DataColumn(label: Text('Hours So Far')),
                  DataColumn(label: Text('Supervisor')),
                ],
                rows: personnel.map((person) {
                  return DataRow(
                    cells: [
                      DataCell(Text(person['name'] as String)),
                      DataCell(Text(person['role'] as String)),
                      DataCell(Text(person['company'] as String)),
                      DataCell(Text(person['type'] as String)),
                      DataCell(Text(person['shift'] as String)),
                      DataCell(Text(person['timeIn'] as String)),
                      DataCell(Text(person['hours'] as String)),
                      DataCell(
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: person['supervisor'] as String,
                            items: ['Select', 'Supervisor 1', 'Supervisor 2'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (_) {},
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _AssessmentTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _AssessmentTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 16),
          _buildChecklist(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {'label': 'Open', 'value': '8', 'color': blue},
      {'label': 'Completed', 'value': '0', 'color': green},
      {'label': 'Total', 'value': '8', 'color': yellow},
      {'label': '% Complete', 'value': '0%', 'color': lightGray},
    ];
    return isMobile
        ? Column(
            children: cards.map((card) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card['label']}:',
                            style: TextStyle(
                              fontSize: 13,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['value'] as String,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: card['color'] as Color,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        : Row(
            children: cards.map((card) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: card == cards.last ? 0 : 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card['label']}:',
                        style: TextStyle(
                          fontSize: 13,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card['value'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: card['color'] as Color,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }

  Widget _buildChecklist() {
    final items = [
      {'step': 'Create MCR', 'responsible': 'Engineering', 'status': 'Started'},
      {'step': 'Notify Claims & Engineering', 'responsible': 'Safety Officer', 'status': 'Not Started'},
      {'step': 'Establish ICP (site access verified)', 'responsible': 'IC', 'status': 'Not Started'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.assignment_outlined, size: 18, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'All Steps (Assessment Checklist)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          if (isMobile)
            ...items.map((item) {
              final statusColor = item['status'] == 'Started' ? green : red;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          item['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 20,
                          color: statusColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item['step'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Responsible: ${item['responsible']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item['status'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                columnSpacing: 20,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text('Step')),
                  DataColumn(label: Text('Responsible Party')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Evidence')),
                ],
                rows: items.map((item) {
                  final statusColor = item['status'] == 'Started' ? green : red;
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            Icon(
                              item['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                              size: 18,
                              color: statusColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item['step'] as String,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(item['responsible'] as String)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item['status'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                      DataCell(Icon(Icons.attach_file, size: 18, color: lightGray)),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _RepairTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _RepairTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 16),
          _buildTaskList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {'label': 'Open', 'value': '3', 'color': blue},
      {'label': 'Completed', 'value': '0', 'color': green},
      {'label': 'Total', 'value': '3', 'color': yellow},
      {'label': '% Complete', 'value': '0%', 'color': lightGray},
    ];
    return isMobile
        ? Column(
            children: cards.map((card) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card['label']}:',
                            style: TextStyle(
                              fontSize: 13,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['value'] as String,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: card['color'] as Color,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        : Row(
            children: cards.map((card) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: card == cards.last ? 0 : 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card['label']}:',
                        style: TextStyle(
                          fontSize: 13,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card['value'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: card['color'] as Color,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }

  Widget _buildTaskList() {
    final tasks = [
      {'step': 'Use "Identifying Source of Leak" Checklist (Pg. 4)', 'responsible': 'Engineering', 'status': 'Not Started'},
      {'step': 'Identify ideal purge locations to prevent further outage (use engineering data)', 'responsible': 'Engineering', 'status': 'Not Started'},
      {'step': 'Verify vacuum truck fittings (2" cam-lock and 2" → ¾" adaptors available)', 'responsible': 'Engineering', 'status': 'Not Started'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.build_outlined, size: 18, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pre-Operation Setup',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: white),
                          const SizedBox(width: 4),
                          Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMobile)
            ...tasks.map((task) {
              final statusColor = red;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.radio_button_unchecked, size: 20, color: statusColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            task['step'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Responsible: ${task['responsible']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              task['status'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                columnSpacing: 20,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text('Step')),
                  DataColumn(label: Text('Responsible Party')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Evidence')),
                ],
                rows: tasks.map((task) {
                  final statusColor = red;
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            Icon(Icons.radio_button_unchecked, size: 18, color: statusColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                task['step'] as String,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(task['responsible'] as String)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task['status'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                      DataCell(Row(
                        children: [
                          Icon(Icons.attach_file, size: 18, color: lightGray),
                          const SizedBox(width: 4),
                          Text('0', style: TextStyle(fontSize: 12, color: lightGray)),
                        ],
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _RestorationTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _RestorationTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 16),
          _buildChecklist(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {'label': 'Open', 'value': '5', 'color': blue},
      {'label': 'Completed', 'value': '0', 'color': green},
      {'label': 'Total', 'value': '5', 'color': yellow},
      {'label': '% Complete', 'value': '0%', 'color': lightGray},
    ];
    return isMobile
        ? Column(
            children: cards.map((card) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card['label']}:',
                            style: TextStyle(
                              fontSize: 13,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['value'] as String,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: card['color'] as Color,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        : Row(
            children: cards.map((card) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: card == cards.last ? 0 : 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card['label']}:',
                        style: TextStyle(
                          fontSize: 13,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card['value'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: card['color'] as Color,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }

  Widget _buildChecklist() {
    final items = [
      {'task': 'Pressure test completed for Segment A', 'responsible': 'Engineering', 'status': 'Started'},
      {'task': 'Pressure test in progress for Segment B', 'responsible': 'Engineering', 'status': 'Not Started'},
      {'task': 'Inspect and reinstall regulators and meters', 'responsible': 'M&R Crew', 'status': 'Not Started'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.refresh_outlined, size: 18, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Restoration Checklist',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: white),
                          const SizedBox(width: 4),
                          Text(
                            'Add Task',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMobile)
            ...items.map((item) {
              final statusColor = item['status'] == 'Started' ? red : red;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          item['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 20,
                          color: statusColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item['task'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Responsible: ${item['responsible']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item['status'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                columnSpacing: 20,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text('Task')),
                  DataColumn(label: Text('Responsible Party')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Evidence')),
                ],
                rows: items.map((item) {
                  final statusColor = item['status'] == 'Started' ? red : red;
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            Icon(
                              item['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                              size: 18,
                              color: statusColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item['task'] as String,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(item['responsible'] as String)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item['status'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                      DataCell(Icon(Icons.attach_file, size: 18, color: lightGray)),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _CloseoutTabView extends StatelessWidget {
  final Map<String, dynamic> incident;
  final bool isMobile;
  const _CloseoutTabView({required this.incident, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 16 : 20, isMobile ? 28 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 16),
          _buildTasksTable(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final cards = [
      {'label': 'Open', 'value': '5', 'color': blue},
      {'label': 'Completed', 'value': '0', 'color': green},
      {'label': 'Total', 'value': '5', 'color': yellow},
    ];
    return isMobile
        ? Column(
            children: cards.map((card) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${card['label']}:',
                            style: TextStyle(
                              fontSize: 13,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['value'] as String,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: card['color'] as Color,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        : Row(
            children: cards.map((card) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: card == cards.last ? 0 : 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${card['label']}:',
                        style: TextStyle(
                          fontSize: 13,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card['value'] as String,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: card['color'] as Color,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
  }

  Widget _buildTasksTable() {
    final tasks = [
      {'task': 'Pressure test completed for Segment A', 'responsible': 'Safety Officer / GEC', 'status': 'Started'},
      {'task': 'Prepare CPUC / PHMSA Report', 'responsible': 'Engineering / Compliance', 'status': 'Not Started'},
      {'task': 'Environmental Summary & Disposal Documentation', 'responsible': 'FER / Vendor', 'status': 'Not Started'},
    ];
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.access_time_outlined, size: 18, color: primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Closeout & Reporting Tasks',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: white),
                          const SizedBox(width: 4),
                          Text(
                            'Add Report',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isMobile)
            ...tasks.map((task) {
              final statusColor = task['status'] == 'Started' ? primary : red;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          task['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                          size: 20,
                          color: statusColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            task['task'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Responsible: ${task['responsible']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              task['status'] as String,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8F9FA)),
                headingTextStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                dataTextStyle: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                columnSpacing: 20,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text('Task')),
                  DataColumn(label: Text('Responsible Party')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Evidence')),
                ],
                rows: tasks.map((task) {
                  final statusColor = task['status'] == 'Started' ? primary : red;
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            Icon(
                              task['status'] == 'Started' ? Icons.check_circle : Icons.radio_button_unchecked,
                              size: 18,
                              color: statusColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                task['task'] as String,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(task['responsible'] as String)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task['status'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                      DataCell(Row(
                        children: [
                          Icon(Icons.attach_file, size: 18, color: lightGray),
                          const SizedBox(width: 4),
                          Text('1 file', style: TextStyle(fontSize: 12, color: lightGray)),
                        ],
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
