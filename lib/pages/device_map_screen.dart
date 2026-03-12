import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../api/api_service.dart';
import '../api/api_constants.dart';
import '../api/models/response_models.dart';
import '../widgets/network_image_widget.dart';
import 'dart:async';

class DeviceMapScreen extends StatefulWidget {
  final MapDevice? selectedDevice;

  const DeviceMapScreen({Key? key, this.selectedDevice}) : super(key: key);

  @override
  State<DeviceMapScreen> createState() => _DeviceMapScreenState();
}

class _DeviceMapScreenState extends State<DeviceMapScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  List<MapDevice> _mapDevices = [];
  List<MapDevice> _filteredDevices = [];
  MapDevice? _selectedDevice;
  bool _isLoading = true;
  String? _errorMessage;
  double _zoomLevel = 15.0;
  LatLng? _initialCenter;
  bool _showLegend = false;
  bool _isSatelliteMode = false; // false = street mode, true = satellite mode

  @override
  void initState() {
    super.initState();
    _selectedDevice = widget.selectedDevice;
    _loadMapData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadMapData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getMapData();

      if (response.success && response.data != null) {
        setState(() {
          _mapDevices = response.data!;
          _filteredDevices = _mapDevices;
          _isLoading = false;
        });

        _setInitialCameraPosition();
      } else {
        setState(() {
          _errorMessage = response.error ?? 'Failed to load map data';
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

  void _setInitialCameraPosition() {
    if (_filteredDevices.isEmpty) return;

    // Find first device with valid location
    MapDevice? firstDeviceWithLocation;
    for (var device in _filteredDevices) {
      if (device.latitude != null &&
          device.longitude != null &&
          device.hasLocation == true) {
        firstDeviceWithLocation = device;
        break;
      }
    }

    if (firstDeviceWithLocation != null) {
      _initialCenter = LatLng(
        firstDeviceWithLocation.latitude!,
        firstDeviceWithLocation.longitude!,
      );

      // If there's a selected device, focus on it instead
      if (_selectedDevice != null &&
          _selectedDevice!.latitude != null &&
          _selectedDevice!.longitude != null &&
          _selectedDevice!.hasLocation == true) {
        _initialCenter = LatLng(
          _selectedDevice!.latitude!,
          _selectedDevice!.longitude!,
        );
      }

      setState(() {});
    }
  }

  Future<void> _focusOnDevice(MapDevice device) async {
    if (device.latitude == null ||
        device.longitude == null ||
        device.hasLocation != true) {
      return;
    }

    final target = LatLng(device.latitude!, device.longitude!);
    _mapController.move(target, _zoomLevel);
  }

  void _selectDevice(MapDevice device) {
    setState(() {
      _selectedDevice = device;
    });
    _focusOnDevice(device);
  }

  void _showDeviceDetailsDialog() {
    if (_selectedDevice == null) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VIN: ${_selectedDevice!.vinSerial ?? 'N/A'}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (_selectedDevice!.latitude != null &&
                                _selectedDevice!.longitude != null)
                              Text(
                                '${_selectedDevice!.latitude!.toStringAsFixed(6)}, ${_selectedDevice!.longitude!.toStringAsFixed(6)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  fontFamily: 'BricolageGrotesque',
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.black,
                          size: 20,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                // Logo Section
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  child:
                      _selectedDevice?.imageUrl != null &&
                          _buildImageUrl(_selectedDevice!.imageUrl) != null
                      ? NetworkImageWidget(
                          imageUrl: _buildImageUrl(_selectedDevice!.imageUrl)!,
                          height: 60,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorWidget: Container(
                            height: 60,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage('assets/images/logo.png'),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        )
                      : Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B35),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Center(
                                child: Text(
                                  'C',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              height: 40,
                              width: 120,
                              decoration: const BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    'assets/images/logo.png',
                                  ),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                // Divider
                Divider(
                  height: 1,
                  thickness: 1,
                  color: const Color(0xFFE5E5EA),
                ),
                // Device Information
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEVICE INFORMATION',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: lightGray,
                            fontFamily: 'BricolageGrotesque',
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Equipment Description
                        _buildInfoRowWithDivider(
                          '',
                          _selectedDevice!.equipmentDescription ??
                              _selectedDevice!.displayName ??
                              _selectedDevice!.deviceName ??
                              'N/A',
                        ),
                        // VIN / SERIAL
                        _buildInfoRowWithDivider(
                          'VIN / SERIAL',
                          _selectedDevice!.vinSerial ?? 'N/A',
                        ),
                        // LICENSE PLATE
                        _buildInfoRowWithDivider(
                          'LICENSE PLATE',
                          _selectedDevice!.licensePlate ?? 'N/A',
                        ),
                        // VELAVU TAG ID
                        _buildInfoRowWithDivider(
                          'VELAVU TAG ID',
                          _selectedDevice!.tagMaster?.tagId ??
                              _selectedDevice!.tagMaster?.select2Text ??
                              'N/A',
                        ),
                        // STATUS
                        _buildStatusRow(),
                        // BATTERY LEVEL
                        if (_selectedDevice!.batteryLevel != null)
                          _buildInfoRowWithDivider(
                            'BATTERY LEVEL',
                            '${_selectedDevice!.batteryLevel}%',
                          ),
                        // LOCATION
                        if (_selectedDevice!.latitude != null &&
                            _selectedDevice!.longitude != null)
                          _buildInfoRowWithDivider(
                            'LOCATION',
                            '${_selectedDevice!.latitude!.toStringAsFixed(6)}, ${_selectedDevice!.longitude!.toStringAsFixed(6)}',
                          ),
                        // COMPANY
                        if (_selectedDevice!.company != null)
                          _buildInfoRowWithDivider(
                            'COMPANY',
                            _selectedDevice!.company!.companyName,
                          ),
                        // SUPPLIER
                        if (_selectedDevice!.supplier != null)
                          _buildInfoRowWithDivider(
                            'SUPPLIER',
                            _selectedDevice!.supplier!.name,
                          ),
                        // MANUFACTURER
                        if (_selectedDevice!.manufacturer != null)
                          _buildInfoRowWithDivider(
                            'MANUFACTURER',
                            _selectedDevice!.manufacturer!.name,
                          ),
                        // CUSTODIAN
                        if (_selectedDevice!.custodian != null &&
                            _selectedDevice!.custodian!.isNotEmpty)
                          _buildInfoRowWithDivider(
                            'CUSTODIAN',
                            _selectedDevice!.custodian!,
                          ),
                        // CURRENT SPEED
                        if (_selectedDevice!.currentSpeed != null)
                          _buildInfoRowWithDivider(
                            'CURRENT SPEED',
                            '${_selectedDevice!.currentSpeed!.toStringAsFixed(1)} km/h',
                          ),
                        // LAST SEEN
                        if (_selectedDevice!.lastSeen != null)
                          _buildInfoRowWithDivider(
                            'LAST SEEN',
                            _selectedDevice!.lastSeen!,
                          ),
                        // LAST LOCATION UPDATE
                        if (_selectedDevice!.lastLocationUpdate != null)
                          _buildInfoRowWithDivider(
                            'LAST LOCATION UPDATE',
                            _selectedDevice!.lastLocationUpdate!,
                          ),
                        // GPS ENABLED
                        if (_selectedDevice!.isGpsEnabled != null)
                          _buildInfoRowWithDivider(
                            'GPS ENABLED',
                            _selectedDevice!.isGpsEnabled == true
                                ? 'Yes'
                                : 'No',
                          ),
                        // DEVICE STATUS
                        if (_selectedDevice!.deviceStatus != null)
                          _buildInfoRowWithDivider(
                            'DEVICE STATUS',
                            _selectedDevice!.deviceStatus!,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _buildImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return null;
    }

    // If the path is already a full URL, return it
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      final uri = Uri.tryParse(imageUrl);
      if (uri != null && uri.hasScheme) {
        return uri.toString();
      }
    }

    // Remove leading slash if present to avoid double slashes
    String cleanPath = imageUrl.startsWith('/')
        ? imageUrl.substring(1)
        : imageUrl;

    // Ensure base URL doesn't have trailing slash
    String base = ApiConstants.base.endsWith('/')
        ? ApiConstants.base.substring(0, ApiConstants.base.length - 1)
        : ApiConstants.base;

    // Use Uri.resolve to properly construct and encode the URL
    try {
      final baseUri = Uri.parse(base);
      final pathUri = Uri(path: cleanPath);
      final resolvedUri = baseUri.resolveUri(pathUri);
      return resolvedUri.toString();
    } catch (e) {
      // Fallback: manual construction
      String fullUrl = '$base/$cleanPath';
      return fullUrl;
    }
  }

  // Extract unique equipment types from device list
  List<String> _getUniqueEquipmentTypes() {
    final equipmentSet = <String>{};
    for (var device in _mapDevices) {
      if (device.equipmentDescription != null &&
          device.equipmentDescription!.isNotEmpty) {
        equipmentSet.add(device.equipmentDescription!);
      }
    }
    return equipmentSet.toList()..sort();
  }

  // Extract unique companies from device list
  List<String> _getUniqueCompanies() {
    final companySet = <String>{};
    for (var device in _mapDevices) {
      if (device.company != null && device.company!.companyName.isNotEmpty) {
        companySet.add(device.company!.companyName);
      }
    }
    return companySet.toList()..sort();
  }

  // Generate color for equipment type based on index
  Color _getEquipmentColor(int index) {
    final colors = [
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFF10B981), // Green
      const Color(0xFFF59E0B), // Orange
      const Color(0xFFEF4444), // Red
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFFEC4899), // Pink
    ];
    return colors[index % colors.length];
  }

  // Generate color for company based on index
  Color _getCompanyColor(int index) {
    final colors = [
      const Color(0xFF14B8A6), // Teal
      const Color(0xFF0D9488), // Darker teal
      const Color(0xFF0891B2), // Sky blue
      const Color(0xFF0284C7), // Blue
      const Color(0xFF059669), // Emerald
    ];
    return colors[index % colors.length];
  }

  // Get tile URL based on map mode
  String _getTileUrl() {
    if (_isSatelliteMode) {
      // Esri World Imagery (Satellite) - uses {z}/{y}/{x} format (TMS)
      return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
    } else {
      // OpenStreetMap (Street) - uses {z}/{x}/{y} format (XYZ)
      return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  // Toggle map mode between street and satellite
  void _toggleMapMode() {
    setState(() {
      _isSatelliteMode = !_isSatelliteMode;
    });
  }

  // Build legend card widget
  Widget _buildLegendCard() {
    final equipmentTypes = _getUniqueEquipmentTypes();
    final companies = _getUniqueCompanies();

    if (equipmentTypes.isEmpty && companies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with close button
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Legend',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showLegend = false;
                    });
                  },
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          // Equipment Types Section
          if (equipmentTypes.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'EQUIPMENT TYPES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...equipmentTypes.asMap().entries.map((entry) {
              final index = entry.key;
              final equipment = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        // color: _getEquipmentColor(index),
                        color: primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        equipment,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          fontFamily: 'BricolageGrotesque',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
          ],
          // Companies Section
          if (companies.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'COMPANIES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...companies.asMap().entries.map((entry) {
              final index = entry.key;
              final company = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        // color: _getCompanyColor(index),
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        company,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          fontFamily: 'BricolageGrotesque',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  void _zoomIn() {
    setState(() {
      _zoomLevel = (_zoomLevel + 1).clamp(1.0, 20.0);
    });
    final currentCenter = _mapController.camera.center;
    _mapController.move(currentCenter, _zoomLevel);
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel = (_zoomLevel - 1).clamp(1.0, 20.0);
    });
    final currentCenter = _mapController.camera.center;
    _mapController.move(currentCenter, _zoomLevel);
  }

  void _filterDevices(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredDevices = _mapDevices;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredDevices = _mapDevices.where((device) {
          final vinSerial = device.vinSerial?.toLowerCase() ?? '';
          final licensePlate = device.licensePlate?.toLowerCase() ?? '';
          final deviceName = device.deviceName?.toLowerCase() ?? '';
          final displayName = device.displayName?.toLowerCase() ?? '';
          final tagId = device.tagMaster?.tagId?.toLowerCase() ?? '';
          final equipmentDesc =
              device.equipmentDescription?.toLowerCase() ?? '';

          return vinSerial.contains(lowerQuery) ||
              licensePlate.contains(lowerQuery) ||
              deviceName.contains(lowerQuery) ||
              displayName.contains(lowerQuery) ||
              tagId.contains(lowerQuery) ||
              equipmentDesc.contains(lowerQuery);
        }).toList();
      }
    });
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    for (var device in _filteredDevices) {
      if (device.latitude != null &&
          device.longitude != null &&
          device.hasLocation == true) {
        final isSelected = _selectedDevice?.id == device.id;

        markers.add(
          Marker(
            point: LatLng(device.latitude!, device.longitude!),
            width: 35,
            height: 35,
            child: GestureDetector(
              onTap: () => _selectDevice(device),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? primary : Colors.white,
                  shape: BoxShape.circle,
                  // border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.location_on,
                    color: Color.fromRGBO(39, 98, 180, 1.0),
                    size: 35,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        // title: const Text('Device Map'),
        // backgroundColor: primary,
        // foregroundColor: white,
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu,
                color: primary, // your icon color
              ),
            ),
          ),
        ),
        iconTheme: IconThemeData(color: primary),
      ),
      backgroundColor: lightBackground,
      drawer: Container(
        width: 300,
        color: const Color(0xFFF5F5F5),
        child: SafeArea(
          child: Column(
            children: [
              // Assets Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(Icons.list, color: primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Assets',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_filteredDevices.where((d) => d.hasLocation == true).length}',
                        style: const TextStyle(
                          color: white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterDevices,
                  decoration: InputDecoration(
                    hintText: 'Search assets...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                    prefixIcon: Icon(Icons.search, color: lightGray, size: 20),
                    filled: true,
                    fillColor: white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: const Color(0xFFE5E5EA)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: const Color(0xFFE5E5EA)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: primary, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Asset List
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: primary))
                    : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: TextStyle(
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
                                foregroundColor: white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _filteredDevices.isEmpty
                    ? Center(
                        child: Text(
                          'No devices found',
                          style: TextStyle(
                            color: lightGray,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredDevices.length,
                        itemBuilder: (context, index) {
                          final device = _filteredDevices[index];
                          final isSelected = _selectedDevice?.id == device.id;
                          final hasLocation =
                              device.hasLocation == true &&
                              device.latitude != null &&
                              device.longitude != null;

                          return GestureDetector(
                            onTap: hasLocation
                                ? () => _selectDevice(device)
                                : null,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primary.withOpacity(0.1)
                                    : white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? primary
                                      : const Color(0xFFE5E5EA),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: hasLocation
                                              ? (device.formattedActiveStatus ==
                                                        'Active'
                                                    ? Colors.green
                                                    : Colors.grey)
                                              : Colors.grey,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'VIN: ${device.vinSerial ?? 'N/A'}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: mainTextColor,
                                            fontFamily: 'BricolageGrotesque',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${device.equipmentDescription ?? 'Unknown'} | ${device.tagMaster?.tagId ?? device.tagMaster?.select2Text ?? 'N/A'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mainTextColor,
                                      fontFamily: 'BricolageGrotesque',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (device.batteryLevel != null)
                                        Text(
                                          'Battery: ${device.batteryLevel}%',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: lightGray,
                                            fontFamily: 'BricolageGrotesque',
                                          ),
                                        ),
                                      if (device.batteryLevel != null) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          '|',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: lightGray,
                                            fontFamily: 'BricolageGrotesque',
                                          ),
                                        ),
                                      ],
                                      const SizedBox(width: 8),
                                      Text(
                                        device.formattedActiveStatus ??
                                            device.deviceStatus ??
                                            'N/A',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color:
                                              device.formattedActiveStatus ==
                                                  'Active'
                                              ? Colors.green
                                              : lightGray,
                                          fontFamily: 'BricolageGrotesque',
                                        ),
                                      ),
                                      if (!hasLocation) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          '|',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: lightGray,
                                            fontFamily: 'BricolageGrotesque',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'No Location',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.orange,
                                            fontFamily: 'BricolageGrotesque',
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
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
                      foregroundColor: white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                // OpenStreetMap
                _initialCenter != null
                    ? FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _initialCenter!,
                          initialZoom: _zoomLevel,
                          minZoom: 1.0,
                          maxZoom: 20.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: _getTileUrl(),
                            userAgentPackageName: 'com.tarrance.eztrackrental',
                            maxZoom: 19,
                          ),
                          MarkerLayer(markers: _buildMarkers()),
                        ],
                      )
                    : Center(
                        child: Text(
                          'No devices with location data',
                          style: TextStyle(
                            color: lightGray,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                      ),
                // Zoom Controls
                Positioned(
                  right: 16,
                  top: 100,
                  child: Column(
                    children: [
                      FloatingActionButton(
                        heroTag: 'zoom_in',
                        mini: true,
                        onPressed: _zoomIn,
                        backgroundColor: white,
                        child: Icon(Icons.add, color: primary),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        heroTag: 'zoom_out',
                        mini: true,
                        onPressed: _zoomOut,
                        backgroundColor: white,
                        child: Icon(Icons.remove, color: primary),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        heroTag: 'legend_toggle',
                        mini: true,
                        onPressed: () {
                          setState(() {
                            _showLegend = !_showLegend;
                          });
                        },
                        backgroundColor: _showLegend ? primary : white,
                        child: Icon(
                          Icons.info_outline,
                          color: _showLegend ? white : primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton(
                        heroTag: 'map_mode_toggle',
                        mini: true,
                        onPressed: _toggleMapMode,
                        backgroundColor: _isSatelliteMode ? primary : white,
                        child: Icon(
                          _isSatelliteMode ? Icons.map : Icons.satellite_alt,
                          color: _isSatelliteMode ? white : primary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Legend Card
                if (_showLegend)
                  Positioned(left: 16, top: 100, child: _buildLegendCard()),
                // Map Popup (when device is selected)
                if (_selectedDevice != null)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      width: 280,
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: const Color(0xFFE5E5EA),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'VIN: ${_selectedDevice!.vinSerial ?? 'N/A'}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: mainTextColor,
                                      fontFamily: 'BricolageGrotesque',
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () =>
                                      setState(() => _selectedDevice = null),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                          // Content
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedDevice!.equipmentDescription ??
                                      'Unknown',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: mainTextColor,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (_selectedDevice!.batteryLevel != null)
                                  Text(
                                    'Battery: ${_selectedDevice!.batteryLevel}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: lightGray,
                                      fontFamily: 'BricolageGrotesque',
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  'Status: ${_selectedDevice!.formattedActiveStatus ?? _selectedDevice!.deviceStatus ?? 'N/A'}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: lightGray,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _showDeviceDetailsDialog,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                      foregroundColor: white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      'View Details',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'BricolageGrotesque',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildInfoRowWithDivider(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 16),
        Divider(height: 1, thickness: 1, color: const Color(0xFFE5E5EA)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStatusRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STATUS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: lightGray,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _selectedDevice!.formattedActiveStatus == 'Active'
                ? Colors.green.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _selectedDevice!.formattedActiveStatus == 'Active'
                  ? Colors.green
                  : Colors.grey,
              width: 1,
            ),
          ),
          child: Text(
            _selectedDevice!.formattedActiveStatus ??
                _selectedDevice!.deviceStatus ??
                'N/A',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _selectedDevice!.formattedActiveStatus == 'Active'
                  ? Colors.green
                  : Colors.grey,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ),
        const SizedBox(height: 16),
        Divider(height: 1, thickness: 1, color: const Color(0xFFE5E5EA)),
        const SizedBox(height: 16),
      ],
    );
  }
}
