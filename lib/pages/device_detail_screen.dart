import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';
import '../controllers/device_controller.dart';
import '../models/device.dart';
import 'device_checkin_screen.dart';
import 'device_checkout_screen.dart';

class DeviceDetailScreen extends StatefulWidget {
  final String deviceId;

  const DeviceDetailScreen({
    Key? key,
    required this.deviceId,
  }) : super(key: key);

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  final DeviceController _deviceController = Get.find<DeviceController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: Obx(() {
          final device = _deviceController.getDeviceById(widget.deviceId);
          if (device == null) {
            return Center(
              child: Text(
                'Device not found',
                style: TextStyle(
                  fontSize: 16,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCheckOutSection(device),
                const SizedBox(height: 20),
                _buildCheckInSection(device),
              ],
            ),
          );
        }),
      ),
      floatingActionButton: Obx(() {
        final device = _deviceController.getDeviceById(widget.deviceId);
        if (device == null) return const SizedBox.shrink();
        
        return FloatingActionButton.extended(
          onPressed: () {
            Get.to(() => DeviceCheckinScreen(deviceId: widget.deviceId));
          },
          backgroundColor: primary,
          icon: const Icon(Icons.check_circle, color: white),
          label: const Text(
            'Check In',
            style: TextStyle(
              color: white,
              fontFamily: 'BricolageGrotesque',
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCheckOutSection(Device device) {
    return Container(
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: device.checkInRecords.isEmpty
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.start,
              children: [
                Text(
                  'CHECK OUT',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                if (device.checkInRecords.isEmpty)
                  ElevatedButton(
                    onPressed: () {
                    
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: white,
                    ),
                    child: const Text(
                      'Update',
                      style: TextStyle(
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (device.photo != null) ...[
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    device.photo!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            _buildDetailRow('Supplier:', device.supplier ?? 'N/A'),
            _buildDetailRow('Make:', device.make ?? 'N/A'),
            _buildDetailRow('Model:', device.model ?? 'N/A'),
            _buildDetailRow('VIN / Serial:', device.vinSerial ?? 'N/A'),
            _buildDetailRow('License Plate:', device.licensePlate ?? 'N/A'),
            _buildDetailRow('Mileage:', device.mileage?.toString() ?? 'N/A'),
            _buildDetailRow('Responsible Party:', device.responsibleParty ?? 'N/A'),
            _buildDetailRow('Condition:', device.condition ?? 'N/A'),
            _buildDetailRow('GPS Tag:', device.gpsTag ?? 'N/A'),
            if (device.notes != null && device.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                device.notes!,
                style: TextStyle(
                  fontSize: 14,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
            const SizedBox(height: 12),
            _buildDetailRow(
              'Check Out Timestamp:',
              _formatDateTime(device.checkOutTimestamp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInSection(Device device) {
    if (device.checkInRecords.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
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
        child: Column(
          children: [
            Text(
              'CHECK IN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No check-in records yet',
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CHECK IN RECORDS',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 16),
        ...device.checkInRecords.asMap().entries.map((entry) {
          final index = entry.key;
          final checkIn = entry.value;
          return _buildCheckInCard(device, checkIn, index);
        }),
        const SizedBox(height: 16),
        // Total time on rent
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Time on Rent:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              Text(
                _formatDuration(_deviceController.getTotalTimeOnRent(widget.deviceId)),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primary,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckInCard(Device device, CheckInRecord checkIn, int index) {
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Check In #${index + 1}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Get.to(() => DeviceCheckinScreen(
                      deviceId: widget.deviceId,
                      checkInRecord: checkIn,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: white,
                  ),
                  child: const Text(
                    'Update',
                    style: TextStyle(
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (checkIn.photo != null) ...[
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    checkIn.photo!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            _buildDetailRow('Mileage:', checkIn.mileage?.toString() ?? 'N/A'),
            _buildDetailRow('Condition:', checkIn.condition ?? 'N/A'),
            if (checkIn.notes != null && checkIn.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                checkIn.notes!,
                style: TextStyle(
                  fontSize: 14,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
            const SizedBox(height: 12),
            _buildDetailRow(
              'Check In Timestamp:',
              _formatDateTime(checkIn.checkInTimestamp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return 'N/A';
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    
    if (days > 0) {
      return '$days day${days > 1 ? 's' : ''}, $hours hour${hours > 1 ? 's' : ''}';
    } else if (hours > 0) {
      return '$hours hour${hours > 1 ? 's' : ''}, $minutes minute${minutes > 1 ? 's' : ''}';
    } else {
      return '$minutes minute${minutes > 1 ? 's' : ''}';
    }
  }
}

