import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';
import '../controllers/device_controller.dart';
import '../controllers/filter_controller.dart';
import '../api/models/response_models.dart';
import 'device_checkout_screen.dart';
import 'update_tracking_screen.dart';
import 'device_filter_screen.dart';
import 'tracking_history_screen.dart';
import 'return_device_screen.dart';
import 'assign_device_screen.dart';
import 'device_map_screen.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final DeviceController _deviceController = Get.put(DeviceController());
  final FilterController _filterController = Get.put(FilterController());

  @override
  void initState() {
    super.initState();
    // Load devices with current filters if any are active
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDevicesWithFilters();
    });
  }

  void _loadDevicesWithFilters() {
    final filterParams = _filterController.buildFilterParams();
    _deviceController.loadTrackingDevices(filters: filterParams);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: CommonAppBar(
        action: IconButton(
          icon: Stack(
            children: [
              Icon(Icons.filter_list, color: mainTextColor, size: 24),
              Obx(() {
                if (_filterController.hasActiveFilters) {
                  return Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => const DeviceFilterScreen(),
            );
          },
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (_deviceController.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (_deviceController.errorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${_deviceController.errorMessage.value}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadDevicesWithFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (_deviceController.trackingDevices.isEmpty) {
            return _buildEmptyState();
          }

          return _buildDeviceList();
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => const DeviceCheckoutScreen())?.then((v) {
            _loadDevicesWithFilters();
          });
        },
        backgroundColor: primary,
        child: const Icon(Icons.add, color: white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.devices_other, size: 64, color: lightGray),
          const SizedBox(height: 16),
          Text(
            'No Devices Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add a device',
            style: TextStyle(
              fontSize: 14,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _deviceController.trackingDevices.length,
      itemBuilder: (context, index) {
        final device = _deviceController.trackingDevices[index];
        return _buildDeviceCard(device);
      },
    );
  }

  Widget _buildDeviceCard(TrackingDevice device) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.equipmentDescription.toString(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: mainTextColor,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        device.manufacturer?.name ?? 'Unknown Manufacturer',
                        style: TextStyle(
                          fontSize: 14,
                          color: lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: device.isActive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    device.activeStatusDisplay,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: device.isActive
                          ? Colors.green
                          : Colors.grey,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Supplier:', device.supplier?.name ?? 'N/A'),
            _buildInfoRow('VIN:', device.vinSerial ?? 'N/A'),
            _buildInfoRow('License Plate:', device.licensePlate ?? 'N/A'),
            _buildInfoRow('Velavu Tag ID:', device.tagMaster?.tagId ?? device.tagMaster?.select2Text ?? device.velavuTagId ?? 'N/A'),
            _buildInfoRow('Custodian:', device.custodian ?? device.owner ?? 'N/A'),
            _buildInfoRow('Company:', device.company?.companyName ?? 'N/A'),
            _buildInfoRow('Rental Date:', device.formattedRentalDate ?? 'N/A'),
            _buildInfoRow('Return Date:', device.formattedReturnDate ?? 'N/A'),

            const SizedBox(height: 16),
            _buildActionButtons(device),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(TrackingDevice device) {
    final List<Widget> buttons = [];

    // Edit button (always shown)
    buttons.add(
      Expanded(
        child: _buildActionButton(
          label: 'Edit',
          icon: Icons.edit,
          onPressed: () {
            Get.to(() => UpdateTrackingScreen(device: device))?.then((v) {
              _loadDevicesWithFilters();
            });
          },
        ),
      ),
    );

    // Map button (always shown)
    // buttons.add(const SizedBox(width: 8));
    // buttons.add(
    //   Expanded(
    //     child: _buildActionButton(
    //       label: 'Map',
    //       icon: Icons.map,
    //       onPressed: () {
    //         Get.to(() => DeviceMapScreen(selectedDevice: device));
    //       },
    //     ),
    //   ),
    // );

    // Return button (shown if hideReturn is false)
    if (!device.hideReturn) {
      buttons.add(const SizedBox(width: 8));
      buttons.add(
        Expanded(
          child: _buildActionButton(
            label: 'Return',
            icon: Icons.replay_outlined,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => ReturnDeviceScreen(device: device),
              );
            },
          ),
        ),
      );
    }

    // Assign button (shown if hideAssign is false)
    if (!device.hideAssign) {
      buttons.add(const SizedBox(width: 8));
      buttons.add(
        Expanded(
          child: _buildActionButton(
            label: 'Assign',
            icon: Icons.person_add_outlined,
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AssignDeviceScreen(device: device),
              )?.then((v) {
                _loadDevicesWithFilters();
              });
            },
          ),
        ),
      );
    }

    // Track History button (always shown)
    buttons.add(const SizedBox(width: 8));
    buttons.add(
      Expanded(
        child: _buildActionButton(
          label: 'Track History',
          icon: Icons.history,
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => TrackingHistoryScreen(device: device),
            );
          },
        ),
      ),
    );

    return Row(children: buttons);
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: mainTextColor,
                fontWeight: FontWeight.w500,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontFamily: 'BricolageGrotesque',
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
