import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:eztrak_training_platform/widgets/common_app_bar.dart';
import 'package:eztrak_training_platform/pages/incident_detail_screen.dart';
import 'add_incident_modal.dart';

class _StatusLegendItem {
  final String label;
  final Color color;
  const _StatusLegendItem(this.label, this.color);
}

// Breakpoint for mobile vs desktop layout
const _mobileBreakpoint = 600.0;

// Status colors per reference
const _statusSubmitted = Color(0xFF509BE4); // blue
const _statusValidated = Color(0xFF9B7EDE); // purple
const _statusCompleted = Color(0xFF34C759); // green
const _statusCancelled = Color(0xFF8E8E93); // grey
const _statusInProgress = Color(0xFFF54E00); // orange (primary)

class IncidentListingScreen extends StatefulWidget {
  const IncidentListingScreen({Key? key}) : super(key: key);

  @override
  State<IncidentListingScreen> createState() => _IncidentListingScreenState();
}

class _IncidentListingScreenState extends State<IncidentListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatus;
  String? _selectedSeverity;

  static const List<String> _statusOptions = [
    'Submitted',
    'Validated',
    'Completed',
    'Cancelled',
    'In Progress',
  ];
  static const List<String> _severityOptions = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  // Mock table data for UI - matching reference image
  final List<Map<String, dynamic>> _incidents = [
    {
      'status': 'Validated',
      'phase': 'Validation',
      'progress': '0%',
      'eventType': 'Gas Leak',
      'source': 'Customer',
      'assetType': 'Pipeline,Meter',
      'description': 'Description',
      'intersection': 'Calsburg Rd',
      'location': true, // has location
      'esIndicators': 'No',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
    {
      'status': 'Validated',
      'phase': 'Assessment',
      'progress': '0%',
      'eventType': 'Water in the Main',
      'source': 'Automated Sensor',
      'assetType': '',
      'description': 'Water in main',
      'intersection': 'Walmart',
      'location': true,
      'esIndicators': 'Yes',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
    {
      'status': 'Validated',
      'phase': 'Validation',
      'progress': '0%',
      'eventType': 'Fire / Explosion',
      'source': 'Contractor',
      'assetType': 'Meter',
      'description': 'sfgsdgsdg',
      'intersection': 'sfdgfd;',
      'location': true,
      'esIndicators': 'No',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
    {
      'status': 'Validated',
      'phase': 'Assessment',
      'progress': '0%',
      'eventType': 'Natural Disaster Impact',
      'source': 'Customer',
      'assetType': '',
      'description': 'Texas DESC',
      'intersection': 'Texas',
      'location': true,
      'esIndicators': 'No',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
    {
      'status': 'Validated',
      'phase': 'Validation',
      'progress': '0%',
      'eventType': 'Gas Leak, Fire / Explosion',
      'source': 'Customer',
      'assetType': 'Pipeline',
      'description': 'Texas desc',
      'intersection': 'Wal Ma',
      'location': true,
      'esIndicators': 'Yes',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
    {
      'status': 'Validated',
      'phase': 'Assessment',
      'progress': '0%',
      'eventType': 'Water in the Main, Third-Party Damage, Security Threat / Tampering',
      'source': 'Public Caller',
      'assetType': 'Pipeline',
      'description': 'sfgsdgsdg',
      'intersection': 'Calsburg Rd',
      'location': true,
      'esIndicators': 'No',
      'dateTime': '27 Oct, 2025 03:36 AM',
    },
  ];

  void _openAddIncident() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => const AddIncidentModal(),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Submitted':
        return _statusSubmitted;
      case 'Validated':
        return _statusValidated;
      case 'Completed':
        return _statusCompleted;
      case 'Cancelled':
        return _statusCancelled;
      case 'In Progress':
        return _statusInProgress;
      default:
        return _statusCancelled;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isMobile {
    return MediaQuery.of(context).size.width < _mobileBreakpoint;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(),
      floatingActionButton: Semantics(
        label: 'Add new incident',
        child: FloatingActionButton(
          onPressed: _openAddIncident,
          backgroundColor: primary,
          child: const Icon(Icons.add, color: white, size: 28),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          _isMobile ? 16 : 20,
          _isMobile ? 12 : 16,
          _isMobile ? 16 : 20,
          _isMobile ? 24 : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterBar(),
            SizedBox(height: _isMobile ? 20 : 16),
            _buildSectionHeader(),
            SizedBox(height: _isMobile ? 12 : 10),
            _isMobile ? _buildMobileIncidentList() : _buildTable(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: _isMobile ? 16 : 20, vertical: 12),
          margin: EdgeInsets.fromLTRB(12, 0, 12, 8),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: _buildStatusLegend(),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search incidents...',
          hintStyle: TextStyle(
            fontSize: 14,
            color: lightGray,
            fontFamily: 'BricolageGrotesque',
          ),
          prefixIcon: Icon(Icons.search, size: 20, color: lightGray),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        style: TextStyle(
          fontSize: 14,
          color: mainTextColor,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedStatus,
          isExpanded: true,
          hint: Text(
            'Select Status',
            style: TextStyle(
              fontSize: 14,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: lightGray, size: 20),
          items: _statusOptions
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => setState(() => _selectedStatus = v),
        ),
      ),
    );
  }

  Widget _buildSeverityDropdown() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB8D4E8), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSeverity,
          isExpanded: true,
          hint: Text(
            'Select Severity',
            style: TextStyle(
              fontSize: 14,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: lightGray, size: 20),
          items: _severityOptions
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => setState(() => _selectedSeverity = v),
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'Incidents',
          style: TextStyle(
            fontSize: _isMobile ? 20 : 22,
            fontWeight: FontWeight.bold,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        Text(
          '${_incidents.length} total',
          style: TextStyle(
            fontSize: _isMobile ? 13 : 14,
            color: lightGray,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    if (_isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchField(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildStatusDropdown()),
              const SizedBox(width: 10),
              Expanded(child: _buildSeverityDropdown()),
            ],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(flex: 2, child: _buildSearchField()),
        const SizedBox(width: 12),
        Expanded(child: _buildStatusDropdown()),
        const SizedBox(width: 12),
        Expanded(child: _buildSeverityDropdown()),
        // const SizedBox(width: 12),
        // _buildAddIncidentButton(),
      ],
    );
  }

  Widget _buildStatusLegend() {
    final items = [
      _StatusLegendItem('Submitted', _statusSubmitted),
      _StatusLegendItem('Validated', _statusValidated),
      _StatusLegendItem('Completed', _statusCompleted),
      _StatusLegendItem('Cancelled', _statusCancelled),
      _StatusLegendItem('In Progress', _statusInProgress),
    ];
    final chip = (e) => Padding(
      padding: EdgeInsets.only(right: _isMobile ? 10 : 16, bottom: _isMobile ? 6 : 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: e.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            e.label,
            style: TextStyle(
              fontSize: _isMobile ? 13 : 14,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ],
      ),
    );
    if (_isMobile) {
      return Wrap(
        spacing: 2,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: items.map((e) => chip(e)).toList(),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items.map((e) => chip(e)).toList(),
    );
  }

  void _openIncidentDetail(Map<String, dynamic> incident) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IncidentDetailScreen(incident: incident),
      ),
    );
  }

  Widget _buildMobileIncidentList() {
    if (_incidents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 56, color: lightGray),
              const SizedBox(height: 16),
              Text(
                'No incidents found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your filters or add a new incident',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _incidents.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, i) {
        final row = _incidents[i];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openIncidentDetail(row),
            borderRadius: BorderRadius.circular(12),
            splashColor: primary.withOpacity(0.08),
            highlightColor: primary.withOpacity(0.04),
            child: Container(
              padding: EdgeInsets.all(_isMobile ? 16 : 14),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _statusColor(row['status'] as String),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      row['phase'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                  Text(
                    row['progress'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                row['eventType'] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    row['source'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((row['assetType'] as String).isNotEmpty) ...[
                    Text(
                      ' • ',
                      style: TextStyle(
                        fontSize: 12,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row['assetType'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                row['description'] as String,
                style: TextStyle(
                  fontSize: 12,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      row['intersection'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.location_on,
                    color: primary,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ES: ${row['esIndicators'] as String}',
                    style: TextStyle(
                      fontSize: 12,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  Text(
                    row['dateTime'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              ),
            ],
          ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable() {
    const columns = [
      'Status',
      'Image',
      'Phase',
      'Progress',
      'Event Type',
      'Source',
      'Asset Type',
      'Description',
      'Intersection',
      'Location',
      'ES Indicators',
      'Date/Time',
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
      child: SingleChildScrollView(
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
          columns: columns.map((c) {
            if (c == 'Date/Time') {
              return DataColumn(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(c),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_upward, size: 14, color: lightGray),
                  ],
                ),
              );
            }
            return DataColumn(label: Text(c));
          }).toList(),
          rows: _incidents.map((row) {
            return DataRow(
              onSelectChanged: (_) => _openIncidentDetail(row),
              cells: [
                DataCell(
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _statusColor(row['status'] as String),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                DataCell(Icon(Icons.landscape, color: lightGray, size: 24)),
                DataCell(Text(row['phase'] as String)),
                DataCell(Text(row['progress'] as String)),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      row['eventType'] as String,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
                DataCell(Text(row['source'] as String)),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 100),
                    child: Text(
                      row['assetType'] as String,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Text(
                      row['description'] as String,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 100),
                    child: Text(
                      row['intersection'] as String,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Icon(
                    Icons.location_on,
                    color: primary,
                    size: 20,
                  ),
                ),
                DataCell(Text(row['esIndicators'] as String)),
                DataCell(Text(row['dateTime'] as String)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
