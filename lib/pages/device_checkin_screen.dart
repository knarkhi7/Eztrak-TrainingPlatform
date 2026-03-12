import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';
import '../widgets/form_components.dart';
import '../controllers/device_controller.dart';
import '../models/device.dart';

class DeviceCheckinScreen extends StatefulWidget {
  final String deviceId;
  final CheckInRecord? checkInRecord; // If provided, we're editing

  const DeviceCheckinScreen({
    Key? key,
    required this.deviceId,
    this.checkInRecord,
  }) : super(key: key);

  @override
  State<DeviceCheckinScreen> createState() => _DeviceCheckinScreenState();
}

class _DeviceCheckinScreenState extends State<DeviceCheckinScreen> {
  final DeviceController _deviceController = Get.find<DeviceController>();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  // Form controllers
  final TextEditingController _mileageController = TextEditingController();
  String? _selectedCondition;
  File? _selectedPhoto;
  final TextEditingController _notesController = TextEditingController();

  // Dropdown options (temp data - will be from API in future)
  final List<String> _conditions = ['Excellent', 'Good', 'Fair', 'Poor'];

  @override
  void initState() {
    super.initState();
    // If editing, populate fields
    if (widget.checkInRecord != null) {
      _mileageController.text = widget.checkInRecord!.mileage?.toString() ?? '';
      _selectedCondition = widget.checkInRecord!.condition;
      _notesController.text = widget.checkInRecord!.notes ?? '';
      _selectedPhoto = widget.checkInRecord!.photo;
    }
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedPhoto = File(image.path);
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image from gallery: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _captureImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedPhoto = File(image.path);
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to capture image: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _removeImage() {
    setState(() {
      _selectedPhoto = null;
    });
  }

  void _navigateBackToDevicesTab() {
    if (Get.currentRoute == '/main') {
      return;
    }

    Get.until((route) {
      final isMain = route.settings.name == '/main';
      final isRoot = route.isFirst;
      return isMain || isRoot;
    });
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final checkInRecord = CheckInRecord(
        id: widget.checkInRecord?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        mileage: _mileageController.text.trim().isEmpty ? null : double.tryParse(_mileageController.text.trim()),
        condition: _selectedCondition,
        photo: _selectedPhoto,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        checkInTimestamp: widget.checkInRecord?.checkInTimestamp ?? DateTime.now(),
      );

      if (widget.checkInRecord != null) {
        // Update existing check-in
        _deviceController.updateCheckInRecord(widget.deviceId, widget.checkInRecord!.id, checkInRecord);
        Get.snackbar(
          'Success',
          'Check-in updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        // Add new check-in
        _deviceController.addCheckInRecord(widget.deviceId, checkInRecord);
        Get.snackbar(
          'Success',
          'Device checked in successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      _navigateBackToDevicesTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                _buildFormField(
                  FormTextField(
                    label: 'Mileage',
                    placeholder: 'Enter Mileage',
                    controller: _mileageController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  FormDropdownField(
                    label: 'Condition',
                    placeholder: 'Select Condition',
                    selectedValue: _selectedCondition,
                    items: _conditions,
                    isRequired: true,
                    onChanged: (value) {
                      setState(() {
                        _selectedCondition = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  FormUploadButtons(
                    onUploadPhoto: _pickImageFromGallery,
                    onCapture: _captureImageFromCamera,
                    selectedImage: _selectedPhoto,
                    onRemoveImage: _removeImage,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFormField(
                  FormTextField(
                    label: 'Notes',
                    placeholder: 'Enter Notes',
                    controller: _notesController,
                    maxLines: 3,
                  ),
                ),
                const SizedBox(height: 24),
                FormSubmitButton(
                  text: widget.checkInRecord != null ? 'Update Check In' : 'Check In Device',
                  onPressed: _submitForm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField(Widget child) {
    return Container(
      width: double.infinity,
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

