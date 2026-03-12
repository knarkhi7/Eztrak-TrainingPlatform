import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';

// -----------------------------------------------------------------------------
// API-ready data models for Incident Analytics (replace mock with API response)
// -----------------------------------------------------------------------------

/// Severity summary for top summary cards and "Active Incidents by Severity" chart.
class IncidentSeveritySummary {
  final int unknown;
  final int high;
  final int moderate;
  final int low;

  const IncidentSeveritySummary({
    this.unknown = 0,
    this.high = 0,
    this.moderate = 0,
    this.low = 0,
  });

  int get total => unknown + high + moderate + low;

  /// For API: factory IncidentSeveritySummary.fromJson(Map<String, dynamic> json) => ...
}

/// Single slice for any doughnut chart: label, count, optional color.
class IncidentChartSlice {
  final String label;
  final int count;
  final Color color;

  const IncidentChartSlice({
    required this.label,
    required this.count,
    required this.color,
  });

  /// For API: factory IncidentChartSlice.fromJson(...) or map from API list.
}

/// By-status data for "Incidents by Status" doughnut.
class IncidentStatusSummary {
  final List<IncidentChartSlice> slices;

  const IncidentStatusSummary({required this.slices});

  int get total => slices.fold(0, (sum, s) => sum + s.count);
}

/// By-asset-type for "Active Incidents by Asset Type" doughnut.
class IncidentAssetTypeSummary {
  final List<IncidentChartSlice> slices;

  const IncidentAssetTypeSummary({required this.slices});

  int get total => slices.fold(0, (sum, s) => sum + s.count);
}

/// By-event-type for "Incidents by Event Type" doughnut.
class IncidentEventTypeSummary {
  final List<IncidentChartSlice> slices;

  const IncidentEventTypeSummary({required this.slices});

  int get total => slices.fold(0, (sum, s) => sum + s.count);
}

/// Top-level payload for Incident Analytics. Replace with API response when ready.
class IncidentAnalyticsData {
  final IncidentSeveritySummary severitySummary;
  final IncidentStatusSummary statusSummary;
  final IncidentAssetTypeSummary assetTypeSummary;
  final IncidentEventTypeSummary eventTypeSummary;

  const IncidentAnalyticsData({
    required this.severitySummary,
    required this.statusSummary,
    required this.assetTypeSummary,
    required this.eventTypeSummary,
  });
}

// -----------------------------------------------------------------------------
// Mock data (replace with API fetch in _loadAnalytics())
// -----------------------------------------------------------------------------

IncidentAnalyticsData _mockIncidentAnalyticsData() {
  return IncidentAnalyticsData(
    severitySummary: const IncidentSeveritySummary(
      unknown: 8,
      high: 4,
      moderate: 1,
      low: 1,
    ),
    statusSummary: IncidentStatusSummary(
      slices: [
        const IncidentChartSlice(label: 'Validated', count: 14, color: Color(0xFF9B8FD9)),
      ],
    ),
    assetTypeSummary: IncidentAssetTypeSummary(
      slices: const [
        IncidentChartSlice(label: 'Meter', count: 11, color: Color(0xFF509BE4)),
        IncidentChartSlice(label: 'Pipeline', count: 10, color: Color(0xFFE84B4B)),
        IncidentChartSlice(label: 'Regulator', count: 2, color: Color(0xFFF54E00)),
        IncidentChartSlice(label: 'Valve', count: 1, color: Color(0xFF34C759)),
      ],
    ),
    eventTypeSummary: IncidentEventTypeSummary(
      slices: const [
        IncidentChartSlice(label: 'Water in the Main', count: 8, color: Color(0xFF34C759)),
        IncidentChartSlice(label: 'Gas Leak', count: 3, color: Color(0xFFE84B4B)),
        IncidentChartSlice(label: 'Fire/Explosion', count: 3, color: Color(0xFFF54E00)),
        IncidentChartSlice(label: 'Security Threat / Tampering', count: 2, color: Color(0xFFFFCB66)),
        IncidentChartSlice(label: 'Third-Party Damage', count: 2, color: Color(0xFF5AC8FA)),
        IncidentChartSlice(label: 'Pipeline Rupture', count: 1, color: Color(0xFF509BE4)),
        IncidentChartSlice(label: 'Natural Disaster Impact', count: 1, color: Color(0xFF8E8E93)),
      ],
    ),
  );
}

const _mobileBreakpoint = 600.0;

class DashbordPage extends StatefulWidget {
  const DashbordPage({Key? key}) : super(key: key);

  @override
  State<DashbordPage> createState() => _DashbordPageState();
}

class _DashbordPageState extends State<DashbordPage> {
  IncidentAnalyticsData? _data;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  /// Replace this with API call; set _data from response (or keep mock for UI-only).
  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Simulate network delay; replace with: final res = await api.getIncidentAnalytics();
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    setState(() {
      _data = _mockIncidentAnalyticsData();
      _isLoading = false;
    });
  }

  Future<void> _onRefresh() async {
    await _loadAnalytics();
  }

  bool get _isMobile => MediaQuery.of(context).size.width < _mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: _buildScrollableContent(),
        ),
      ),
    );
  }

  Widget _buildScrollableContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: _isMobile ? 16 : 20, vertical: 16),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: const Center(
          child: CircularProgressIndicator(color: primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    final data = _data;
    if (data == null) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: Center(
          child: Text(
            'No analytics data available',
            style: TextStyle(
              fontSize: 16,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(),
        SizedBox(height: _isMobile ? 12 : 16),
        _buildSummaryCards(data.severitySummary),
        SizedBox(height: _isMobile ? 16 : 20),
        _buildChartsGrid(data),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Failed to load analytics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _loadAnalytics,
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primary,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'Incident Analytics',
      style: TextStyle(
        fontSize: _isMobile ? 24 : 28,
        fontWeight: FontWeight.bold,
        color: mainTextColor,
        fontFamily: 'BricolageGrotesque',
      ),
    );
  }

  Widget _buildSummaryCards(IncidentSeveritySummary s) {
    const severityColors = [
      Color(0xFF8E8E93), // Unknown - grey
      Color(0xFFE84B4B), // High - red
      Color(0xFFF54E00), // Moderate - orange
      Color(0xFF34C759), // Low - green
    ];
    final items = [
      ('Unknown', s.unknown),
      ('High', s.high),
      ('Moderate', s.moderate),
      ('Low', s.low),
    ];

    if (_isMobile) {
      // No horizontal scroll: wrap into grid (2 per row + total full width or 2x3)
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...List.generate(items.length, (i) {
            final (label, value) = items[i];
            return SizedBox(
              width: (MediaQuery.of(context).size.width - 32 - 8) / 2,
              child: _buildSeveritySummaryCard(
                label,
                value,
                severityColors[i],
                icon: Icons.notifications_outlined,
              ),
            );
          }),
          SizedBox(
            width: MediaQuery.of(context).size.width - 32,
            child: _buildTotalCard(s.total),
          ),
        ],
      );
    }

    return Row(
      children: [
        ...List.generate(items.length, (i) {
          final (label, value) = items[i];
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < items.length - 1 ? 8 : 0),
              child: _buildSeveritySummaryCard(
                label,
                value,
                severityColors[i],
                icon: Icons.notifications_outlined,
              ),
            ),
          );
        }),
        const SizedBox(width: 8),
        _buildTotalCard(s.total),
      ],
    );
  }

  Widget _buildSeveritySummaryCard(String label, int value, Color accentColor, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon ?? Icons.circle, size: 16, color: accentColor),
              ),
              const Spacer(),
              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: _isMobile ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
          SizedBox(height: _isMobile ? 4 : 6),
          Text(
            label,
            style: TextStyle(
              fontSize: _isMobile ? 11 : 12,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(int total) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: green.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.list_alt, size: 18, color: green),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total.toString(),
                style: TextStyle(
                  fontSize: _isMobile ? 22 : 26,
                  fontWeight: FontWeight.bold,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              Text(
                'Total Incidents',
                style: TextStyle(
                  fontSize: _isMobile ? 11 : 12,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartsGrid(IncidentAnalyticsData data) {
    final children = [
      _buildDoughnutCard(
        title: 'Active Incidents by Severity',
        total: data.severitySummary.total,
        slices: [
          IncidentChartSlice(label: 'Unknown', count: data.severitySummary.unknown, color: const Color(0xFF8E8E93)),
          IncidentChartSlice(label: 'High', count: data.severitySummary.high, color: const Color(0xFFE84B4B)),
          IncidentChartSlice(label: 'Moderate', count: data.severitySummary.moderate, color: const Color(0xFFF54E00)),
          IncidentChartSlice(label: 'Low', count: data.severitySummary.low, color: const Color(0xFF34C759)),
        ],
      ),
      _buildDoughnutCard(
        title: 'Incidents by Status',
        total: data.statusSummary.total,
        slices: data.statusSummary.slices,
      ),
      _buildDoughnutCard(
        title: 'Active Incidents by Asset Type',
        total: data.assetTypeSummary.total,
        slices: data.assetTypeSummary.slices,
      ),
      _buildDoughnutCard(
        title: 'Incidents by Event Type',
        total: data.eventTypeSummary.total,
        slices: data.eventTypeSummary.slices,
      ),
    ];

    if (_isMobile) {
      return Column(
        children: children
            .map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: c,
                ))
            .toList(),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              children[0],
              const SizedBox(height: 16),
              children[2],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              children[1],
              const SizedBox(height: 16),
              children[3],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDoughnutCard({
    required String title,
    required int total,
    required List<IncidentChartSlice> slices,
  }) {
    final totalCount = slices.fold<int>(0, (s, e) => s + e.count);
    final displayTotal = totalCount > 0 ? totalCount : total;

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
          Text(
            title,
            style: TextStyle(
              fontSize: _isMobile ? 15 : 16,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final size = _isMobile ? 200.0 : 220.0;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildDoughnutLegend(slices, displayTotal),
                  SizedBox(
                    width: size,
                    height: size,
                    child: _DoughnutChart(
                      total: displayTotal,
                      slices: slices,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDoughnutLegend(List<IncidentChartSlice> slices, int total) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: slices.map((s) {
          final pct = total > 0 ? (s.count / total * 100) : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: s.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${s.label}: ${s.count} (${pct.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      fontSize: _isMobile ? 11 : 12,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Doughnut chart using fl_chart PieChart; center shows "X Total" or selected slice value.
class _DoughnutChart extends StatefulWidget {
  final int total;
  final List<IncidentChartSlice> slices;

  const _DoughnutChart({
    required this.total,
    required this.slices,
  });

  @override
  State<_DoughnutChart> createState() => _DoughnutChartState();
}

class _DoughnutChartState extends State<_DoughnutChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final totalValue = widget.slices.fold<double>(0, (s, e) => s + e.count);
    final validSlices = widget.slices.where((s) => s.count > 0).toList();
    
    final sections = totalValue > 0
        ? validSlices.asMap().entries.map((entry) {
            final index = entry.key;
            final slice = entry.value;
            final isTouched = _touchedIndex == index;
            return PieChartSectionData(
              value: slice.count.toDouble(),
              color: slice.color,
              showTitle: false,
              radius: isTouched ? 28 : 24,
              title: '${slice.count}',
              titleStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'BricolageGrotesque',
              ),
            );
          }).toList()
        : <PieChartSectionData>[
            PieChartSectionData(
              value: 1,
              color: lightGray.withOpacity(0.3),
              showTitle: false,
              radius: 24,
            ),
          ];

    final selectedSlice = _touchedIndex != null &&
            _touchedIndex! >= 0 &&
            _touchedIndex! < validSlices.length
        ? validSlices[_touchedIndex!]
        : null;

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 44,
            sectionsSpace: 1,
            startDegreeOffset: 270,
            pieTouchData: PieTouchData(
              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                if (!event.isInterestedForInteractions ||
                    pieTouchResponse == null ||
                    pieTouchResponse.touchedSection == null) {
                  setState(() => _touchedIndex = null);
                  return;
                }
                final touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                // Validate index is within bounds (>= 0 and < validSlices.length)
                if (touchedIndex >= 0 && touchedIndex < validSlices.length) {
                  setState(() => _touchedIndex = touchedIndex);
                } else {
                  setState(() => _touchedIndex = null);
                }
              },
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedSlice != null
                  ? selectedSlice.count.toString()
                  : (totalValue > 0 ? totalValue.toInt() : widget.total).toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            Text(
              selectedSlice != null ? selectedSlice.label : 'Total',
              style: TextStyle(
                fontSize: selectedSlice != null ? 10 : 12,
                color: selectedSlice != null ? mainTextColor : lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }
}
