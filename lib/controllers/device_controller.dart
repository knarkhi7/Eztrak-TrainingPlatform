import 'package:get/get.dart';
import 'package:eztrak_training_platform/models/device.dart';
import 'package:eztrak_training_platform/api/api_service.dart';
import 'package:eztrak_training_platform/api/models/response_models.dart';

class DeviceController extends GetxController {
  final RxList<TrackingDevice> trackingDevices = <TrackingDevice>[].obs;
  final RxList<Device> devices = <Device>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final ApiService _apiService = ApiService();

  @override
  void onInit() {
    super.onInit();
    // Load devices from API
    loadTrackingDevices();
  }

  Future<void> loadTrackingDevices({TrackingFilterParams? filters}) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final response = await _apiService.getTrackingDevices(filters: filters);
      
      if (response.success && response.data != null) {
        trackingDevices.value = response.data!.data;
        errorMessage.value = '';
      } else {
        errorMessage.value = response.error ?? 'Failed to load devices';
        trackingDevices.value = [];
      }
    } catch (e) {
      errorMessage.value = 'Error loading devices: $e';
      trackingDevices.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  void addDevice(Device device) {
    devices.add(device);
    _saveDevices();
  }

  void updateDevice(String deviceId, Device updatedDevice) {
    final index = devices.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      devices[index] = updatedDevice;
      _saveDevices();
    }
  }

  void addCheckInRecord(String deviceId, CheckInRecord checkInRecord) {
    final index = devices.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      final device = devices[index];
      final updatedCheckInRecords = List<CheckInRecord>.from(device.checkInRecords)
        ..add(checkInRecord);
      devices[index] = device.copyWith(checkInRecords: updatedCheckInRecords);
      _saveDevices();
    }
  }

  void updateCheckInRecord(String deviceId, String checkInId, CheckInRecord updatedRecord) {
    final deviceIndex = devices.indexWhere((d) => d.id == deviceId);
    if (deviceIndex != -1) {
      final device = devices[deviceIndex];
      final checkInIndex = device.checkInRecords.indexWhere((c) => c.id == checkInId);
      if (checkInIndex != -1) {
        final updatedCheckInRecords = List<CheckInRecord>.from(device.checkInRecords);
        updatedCheckInRecords[checkInIndex] = updatedRecord;
        devices[deviceIndex] = device.copyWith(checkInRecords: updatedCheckInRecords);
        _saveDevices();
      }
    }
  }

  Device? getDeviceById(String deviceId) {
    try {
      return devices.firstWhere((d) => d.id == deviceId);
    } catch (e) {
      return null;
    }
  }

  void deleteDevice(String deviceId) {
    devices.removeWhere((d) => d.id == deviceId);
    _saveDevices();
  }

  void _saveDevices() {
    // For now, devices are stored in memory
    // In future, this will save to local storage or API
  }

  // Calculate total time on rent
  Duration? getTotalTimeOnRent(String deviceId) {
    final device = getDeviceById(deviceId);
    if (device == null) return null;
    
    if (device.checkInRecords.isEmpty) {
      return DateTime.now().difference(device.checkOutTimestamp);
    }
    
    // Get the latest check-in
    final latestCheckIn = device.checkInRecords
        .reduce((a, b) => a.checkInTimestamp.isAfter(b.checkInTimestamp) ? a : b);
    
    return latestCheckIn.checkInTimestamp.difference(device.checkOutTimestamp);
  }
}

