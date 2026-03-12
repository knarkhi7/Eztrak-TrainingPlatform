import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/form_components.dart';
import '../controllers/dropdown_controller.dart';
import '../controllers/device_controller.dart';
import '../api/models/response_models.dart';
import '../api/models/request_models.dart';
import '../api/api_service.dart';

class ReturnDeviceScreen extends StatefulWidget {
  final TrackingDevice device;

  const ReturnDeviceScreen({
    Key? key,
    required this.device,
  }) : super(key: key);

  @override
  State<ReturnDeviceScreen> createState() => _ReturnDeviceScreenState();
}

class _ReturnDeviceScreenState extends State<ReturnDeviceScreen> {
  final DropdownController _dropdownController = Get.find<DropdownController>();
  final DeviceController _deviceController = Get.find<DeviceController>();
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool _isSubmitting = false.obs;

  // Form controllers
  DateTime? _selectedReturnDate;
  final TextEditingController _mileageController = TextEditingController();
  String? _selectedCondition;
  List<File> _selectedPhotos = []; // Multiple photos
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _mileageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectReturnDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedReturnDate ?? today,
      firstDate: today.subtract(const Duration(days: 3)),
      lastDate: today,
    );

    if (picked != null) {
      setState(() {
        _selectedReturnDate = picked;
      });
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
  }

  String? _formatDateForAPI(DateTime? date) {
    if (date == null) return null;
    // Format: YYYY-MM-DD
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        setState(() {
          _selectedPhotos.addAll(images.map((img) => File(img.path)));
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick images: $e',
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
          _selectedPhotos.add(File(image.path));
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

  void _removeImage(int index) {
    setState(() {
      _selectedPhotos.removeAt(index);
    });
  }
  
  void _removeAllImages() {
    setState(() {
      _selectedPhotos.clear();
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedReturnDate == null) {
      Get.snackbar(
        'Error',
        'Please select a return date',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validate return date: today or up to 3 days back (no future dates)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final returnDateOnly = DateTime(_selectedReturnDate!.year, _selectedReturnDate!.month, _selectedReturnDate!.day);
    if (returnDateOnly.isAfter(today)) {
      Get.snackbar(
        'Error',
        'Return Date cannot be a future date',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (returnDateOnly.isBefore(today.subtract(const Duration(days: 3)))) {
      Get.snackbar(
        'Error',
        'Return Date cannot be more than 3 days in the past',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedCondition == null) {
      Get.snackbar(
        'Error',
        'Please select a condition',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    _isSubmitting.value = true;

    try {
      // Convert condition name to ID
      final condition = _dropdownController.conditions
          .firstWhereOrNull((c) => c.name == _selectedCondition);

      if (condition == null) {
        Get.snackbar(
          'Error',
          'Invalid condition selected',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        _isSubmitting.value = false;
        return;
      }

      // Build request
      final request = TrackingReturnRequest(
        conditionId: condition.id,
        returnDate: _formatDateForAPI(_selectedReturnDate),
        mileage: _mileageController.text.trim().isNotEmpty 
            ? _mileageController.text.trim() 
            : null,
        notes: _notesController.text.trim().isNotEmpty 
            ? _notesController.text.trim() 
            : null,
        photos: _selectedPhotos.isNotEmpty ? _selectedPhotos : null,
      );

      // Call API
      final response = await _apiService.returnTrackingDevice(
        widget.device.id,
        request,
      );

      if (response.success) {
        // Refresh device list
        await _deviceController.loadTrackingDevices();
        Get.back();
        Get.snackbar(
          'Success',
          'Device returned successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );


      } else {
        Get.snackbar(
          'Error',
          response.error ?? 'Failed to return device',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and close button
            Container(
              padding: const EdgeInsets.all(20),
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
                  Text(
                    'Return Device',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: mainTextColor),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            // Form content
            Flexible(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Return Date
                      FormDateField(
                        label: 'Return Date',
                        selectedDate: _formatDate(_selectedReturnDate),
                        isRequired: true,
                        onTap: _selectReturnDate,
                      ),
                      const SizedBox(height: 16),
                      // Mileage
                      FormTextField(
                        label: 'Mileage',
                        placeholder: 'Enter Mileage',
                        controller: _mileageController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Condition
                      Obx(() => FormDropdownField(
                            label: 'Condition',
                            placeholder: 'Select Condition',
                            selectedValue: _selectedCondition,
                            items: _dropdownController.getConditionNames(),
                            isRequired: true,
                            onChanged: (value) {
                              setState(() {
                                _selectedCondition = value;
                              });
                            },
                          )),
                      const SizedBox(height: 16),
                      // Photos (Multiple)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Photos',
                            style: TextStyle(
                              fontSize: 14,
                              color: mainTextColor,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              showModalBottomSheet(
                                useSafeArea: true,
                                context: context,
                                builder: (context) => SafeArea(
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          leading: const Icon(Icons.photo_library),
                                          title: const Text('Choose from Gallery'),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _pickImageFromGallery();
                                          },
                                        ),
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text('Take Photo'),
                                          onTap: () {
                                            Navigator.pop(context);
                                            _captureImageFromCamera();
                                          },
                                        ),
                                        if (_selectedPhotos.isNotEmpty)
                                          ListTile(
                                            leading: const Icon(Icons.delete, color: Colors.red),
                                            title: const Text('Remove All Photos', style: TextStyle(color: Colors.red)),
                                            onTap: () {
                                              Navigator.pop(context);
                                              _removeAllImages();
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: primary),
                              ),
                            ),
                            child: Text(
                              'Add Photos',
                              style: TextStyle(
                                fontSize: 14,
                                color: primary,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ),
                          if (_selectedPhotos.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ...List.generate(_selectedPhotos.length, (index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFFE5E5EA),
                                          width: 1,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          _selectedPhotos[index],
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: IconButton(
                                        icon: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                                        ),
                                        onPressed: () => _removeImage(index),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Notes
                      FormTextField(
                        label: 'Return Notes',
                        placeholder: 'Enter Return Notes',
                        controller: _notesController,
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Save button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: const Color(0xFFE5E5EA),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Obx(() => ElevatedButton(
                    onPressed: _isSubmitting.value ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      disabledBackgroundColor: primary.withOpacity(0.5),
                    ),
                    child: _isSubmitting.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(white),
                            ),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'BricolageGrotesque',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

