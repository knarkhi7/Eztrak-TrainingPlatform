import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/form_components.dart';
import '../widgets/common_app_bar.dart';
import '../controllers/device_controller.dart';
import '../controllers/dropdown_controller.dart';
import '../api/models/response_models.dart';
import '../api/api_service.dart';
import '../api/models/request_models.dart';
// import 'qr_scanner_screen.dart'; // Commented for future QR scanner functionality

class DeviceCheckoutScreen extends StatefulWidget {
  final TrackingDevice? deviceToEdit;

  const DeviceCheckoutScreen({
    Key? key,
    this.deviceToEdit,
  }) : super(key: key);

  @override
  State<DeviceCheckoutScreen> createState() => _DeviceCheckoutScreenState();
}

class _DeviceCheckoutScreenState extends State<DeviceCheckoutScreen> {
  final DeviceController _deviceController = Get.find<DeviceController>();
  final DropdownController _dropdownController = Get.find<DropdownController>();
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  // Form controllers
  String? _selectedSupplier;
  String? _selectedManufacturer;
  final TextEditingController _equipmentDescriptionController = TextEditingController();
  final TextEditingController _vinSerialController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();
  final TextEditingController _custodianController = TextEditingController();
  final TextEditingController _deliveryNotesController = TextEditingController();
  String? _selectedVelavuTagId;
  String? _selectedCompany; // Assigned Company
  String? _selectedCondition; // Condition
  DateTime? _selectedPickUpDate; // Pick Up Date / Rental Date
  DateTime? _selectedAnticipatedReturnDate; // Anticipated Return Date
  File? _selectedPhoto; // Single photo for License Photo
  String? _pickUpDateError;
  String? _anticipatedReturnDateError;

  final RxBool _isSubmitting = false.obs;

  bool get _isEditing => widget.deviceToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing && widget.deviceToEdit != null) {
      _populateFormWithExistingData(widget.deviceToEdit!);
    }
  }

  void _populateFormWithExistingData(TrackingDevice device) {
    _selectedSupplier = device.supplier?.name;
    _selectedManufacturer = device.manufacturer?.name;
    _equipmentDescriptionController.text = device.equipmentDescription ?? device.attachedEquipment?.name ?? device.deviceModel?.name ?? '';
    _vinSerialController.text = device.vinSerial ?? '';
    _licensePlateController.text = device.licensePlate ?? '';
    _custodianController.text = device.owner ?? ''; // Owner is now Custodian
    _selectedVelavuTagId = device.tagMaster?.tagId ?? 
                          device.tagMaster?.select2Text ?? 
                          device.velavuTagId;
    _selectedCompany = device.company?.companyName;
    _selectedCondition = device.condition?.name;
    
    // Parse rental date if available (Pick Up Date)
    if (device.rentalDate != null) {
      try {
        _selectedPickUpDate = DateTime.parse(device.rentalDate!);
      } catch (e) {
        _selectedPickUpDate = null;
      }
    }
    
    // Parse expected return date if available (Anticipated Return Date)
    // Note: API might return this in a different field, adjust as needed
  }

  @override
  void dispose() {
    _equipmentDescriptionController.dispose();
    _vinSerialController.dispose();
    _licensePlateController.dispose();
    _custodianController.dispose();
    _deliveryNotesController.dispose();
    super.dispose();
  }

  Future<void> _selectPickUpDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedPickUpDate ?? today,
      firstDate: today.subtract(const Duration(days: 3)),
      lastDate: today,
    );

    if (picked != null) {
      setState(() {
        _selectedPickUpDate = picked;
        _pickUpDateError = null; // Clear error when date is selected
        
        // Validate Anticipated Return Date if selected (must be today or future, and after Pick Up Date)
        if (_selectedAnticipatedReturnDate != null) {
          final anticipatedDate = DateTime(_selectedAnticipatedReturnDate!.year, _selectedAnticipatedReturnDate!.month, _selectedAnticipatedReturnDate!.day);
          final pickUpDateOnly = DateTime(picked.year, picked.month, picked.day);
          if (anticipatedDate.isBefore(today)) {
            _anticipatedReturnDateError = 'Anticipated Return Date cannot be a past date';
          } else if (!anticipatedDate.isAfter(pickUpDateOnly)) {
            _anticipatedReturnDateError = 'Anticipated Return Date must be after Pick Up Date';
          } else {
            _anticipatedReturnDateError = null;
          }
        }
      });
    }
  }

  Future<void> _selectAnticipatedReturnDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final minDate = _selectedPickUpDate != null
        ? DateTime(_selectedPickUpDate!.year, _selectedPickUpDate!.month, _selectedPickUpDate!.day).add(const Duration(days: 1))
        : today;
    final effectiveFirstDate = minDate.isBefore(today) ? today : minDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedAnticipatedReturnDate ?? effectiveFirstDate,
      firstDate: effectiveFirstDate,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedAnticipatedReturnDate = picked;
        _anticipatedReturnDateError = null; // Clear error when date is selected
        
        // Validate: must be today or future (no past), and after Pick Up Date
        final pickedDateOnly = DateTime(picked.year, picked.month, picked.day);
        if (pickedDateOnly.isBefore(today)) {
          _anticipatedReturnDateError = 'Anticipated Return Date cannot be a past date';
        } else if (_selectedPickUpDate != null) {
          final pickUpDateOnly = DateTime(_selectedPickUpDate!.year, _selectedPickUpDate!.month, _selectedPickUpDate!.day);
          if (!pickedDateOnly.isAfter(pickUpDateOnly)) {
            _anticipatedReturnDateError = 'Anticipated Return Date must be after Pick Up Date';
          } else {
            _anticipatedReturnDateError = null;
          }
        } else {
          _anticipatedReturnDateError = null;
        }
      });
    }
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
        'Failed to pick image: $e',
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

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
  }

  String? _formatDateForApi(DateTime? date) {
    if (date == null) return null;
    // Format as YYYY-MM-DD for API
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // QR Scanner functionality - commented out for future use
  // Future<void> _scanVelavuTag() async {
  //   final result = await Get.to<String>(
  //     () => const QRScannerScreen(title: 'Scan Velavu Tag ID'),
  //   );
  //
  //   if (result != null && result.isNotEmpty) {
  //     setState(() {
  //       _selectedVelavuTagId = result;
  //     });
  //   }
  // }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedSupplier == null) {
      Get.snackbar(
        'Error',
        'Please select a supplier',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedManufacturer == null) {
      Get.snackbar(
        'Error',
        'Please select a manufacturer',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_equipmentDescriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Equipment Description is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_vinSerialController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'VIN / Serial is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_licensePlateController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'License Plate is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedVelavuTagId == null || _selectedVelavuTagId!.isEmpty) {
      Get.snackbar(
        'Error',
        'Velavu Tag ID is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedCompany == null || _selectedCompany!.isEmpty) {
      Get.snackbar(
        'Error',
        'Assigned Company is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_custodianController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Custodian is required',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validate dates (required)
    bool hasDateError = false;
    
    if (_selectedPickUpDate == null) {
      setState(() {
        _pickUpDateError = 'Pick Up Date is required';
      });
      hasDateError = true;
    } else {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final pickUpDateOnly = DateTime(_selectedPickUpDate!.year, _selectedPickUpDate!.month, _selectedPickUpDate!.day);
      if (pickUpDateOnly.isAfter(today)) {
        setState(() {
          _pickUpDateError = 'Pick Up Date cannot be a future date';
        });
        hasDateError = true;
      } else if (pickUpDateOnly.isBefore(today.subtract(const Duration(days: 3)))) {
        setState(() {
          _pickUpDateError = 'Pick Up Date cannot be more than 3 days in the past';
        });
        hasDateError = true;
      } else {
        setState(() {
          _pickUpDateError = null;
        });
      }
    }

    // Anticipated Return Date is optional - only validate when selected (today or future, no past)
    if (_selectedAnticipatedReturnDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final anticipatedDateOnly = DateTime(_selectedAnticipatedReturnDate!.year, _selectedAnticipatedReturnDate!.month, _selectedAnticipatedReturnDate!.day);
      if (anticipatedDateOnly.isBefore(today)) {
        setState(() {
          _anticipatedReturnDateError = 'Anticipated Return Date cannot be a past date';
        });
        hasDateError = true;
      } else if (_selectedPickUpDate != null) {
        final pickUpDateOnly = DateTime(_selectedPickUpDate!.year, _selectedPickUpDate!.month, _selectedPickUpDate!.day);
        if (!anticipatedDateOnly.isAfter(pickUpDateOnly)) {
          setState(() {
            _anticipatedReturnDateError = 'Anticipated Return Date must be after Pick Up Date';
          });
          hasDateError = true;
        } else {
          setState(() {
            _anticipatedReturnDateError = null;
          });
        }
      } else {
        setState(() {
          _anticipatedReturnDateError = null;
        });
      }
    } else {
      setState(() {
        _anticipatedReturnDateError = null;
      });
    }

    if (hasDateError) {
      Get.snackbar(
        'Validation Error',
        'Please fix the date validation errors',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Only create tracking for new devices (not editing)
    if (_isEditing) {
      Get.snackbar(
        'Info',
        'Update functionality not yet implemented',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    // Convert selected names to IDs
    final supplier = _dropdownController.suppliers
        .firstWhereOrNull((s) => s.name == _selectedSupplier);
    final supplierId = supplier?.id;

    final manufacturer = _dropdownController.manufacturers
        .firstWhereOrNull((m) => m.name == _selectedManufacturer);
    final manufacturerId = manufacturer?.id;

    final company = _dropdownController.companies
        .firstWhereOrNull((c) => c.text == _selectedCompany);
    final companyId = company != null ? int.tryParse(company.id) : null;

    // Get TagMaster ID from selected Velavu Tag ID name
    int? tagMasterId;
    if (_selectedVelavuTagId != null && _selectedVelavuTagId!.isNotEmpty) {
      final tagMaster = _dropdownController.tagMasters
          .firstWhereOrNull((t) => t.name == _selectedVelavuTagId);
      tagMasterId = tagMaster?.id;
      
      if (tagMasterId == null) {
        print('⚠️ Warning: Velavu Tag ID "${_selectedVelavuTagId}" not found in tagMasters list');
        print('Available tag masters: ${_dropdownController.tagMasters.map((t) => t.name).toList()}');
      } else {
        print('✅ Found TagMaster ID: $tagMasterId for name: $_selectedVelavuTagId');
      }
    } else {
      print('⚠️ Warning: No Velavu Tag ID selected');
    }

    // Get Condition ID from selected Condition name
    int? conditionId;
    if (_selectedCondition != null && _selectedCondition!.isNotEmpty) {
      final condition = _dropdownController.conditions
          .firstWhereOrNull((c) => c.name == _selectedCondition);
      conditionId = condition?.id;
      
      if (conditionId == null) {
        print('⚠️ Warning: Condition "${_selectedCondition}" not found in conditions list');
        print('Available conditions: ${_dropdownController.conditions.map((c) => c.name).toList()}');
      } else {
        print('✅ Found Condition ID: $conditionId for name: $_selectedCondition');
      }
    }

    // Build request
    final request = TrackingCreateRequest(
      supplierId: supplierId,
      manufacturerId: manufacturerId,
      equipmentDescription: _equipmentDescriptionController.text.trim(),
      vinSerial: _vinSerialController.text.trim(),
      licensePlate: _licensePlateController.text.trim(),
      tagMasterId: tagMasterId,
      custodian: _custodianController.text.trim(),
      companyId: companyId,
      assignDate: _formatDateForApi(_selectedPickUpDate),
      expectedReturnDate: _formatDateForApi(_selectedAnticipatedReturnDate),
      deliveryNotes: _deliveryNotesController.text.trim().isNotEmpty
          ? _deliveryNotesController.text.trim()
          : null,
      conditionId: conditionId,
      photo: _selectedPhoto,
    );

    // Show loading
    _isSubmitting.value = true;

    try {
      final response = await _apiService.createTracking(request);

      _isSubmitting.value = false;

      if (response.success) {
        Get.back();
        Get.snackbar(
          'Success',
          'Tracking device created successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        // Refresh device list
        _deviceController.loadTrackingDevices();

        // Navigate back after a short delay
        // await Future.delayed(const Duration(milliseconds: 500));

      } else {
        Get.snackbar(
          'Error',
          response.error ?? 'Failed to create tracking device',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      _isSubmitting.value = false;
      Get.snackbar(
        'Error',
        'An error occurred: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: CommonAppBar(
        userName:  'Create Tracking',
        greeting: "",
        showBackButton: true,
      ),
      body: SafeArea(
        child: Obx(() {
          // Check if critical dropdowns are still loading
          // Don't block on manufacturers, conditions, or tag masters if they timeout
          final isLoading = _dropdownController.isLoadingSuppliers.value ||
              _dropdownController.isLoadingEquipment.value ||
              _dropdownController.isLoadingCompanies.value;

          if (isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Supplier*
                  _buildFormField(
                    FormDropdownField(
                      label: 'Supplier',
                      placeholder: 'Select Supplier',
                      selectedValue: _selectedSupplier,
                      items: _dropdownController.getSupplierNames().toSet().toList(),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          _selectedSupplier = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Manufacturer*
                  _buildFormField(
                    FormDropdownField(
                      label: 'Manufacturer',
                      placeholder: 'Select Manufacturer',
                      selectedValue: _selectedManufacturer,
                      items: _dropdownController.getManufacturerNames().toSet().toList(),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          _selectedManufacturer = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Equipment Description*
                  _buildFormField(
                    FormTextField(
                      label: 'Equipment Description',
                      placeholder: 'Enter Equipment Description',
                      controller: _equipmentDescriptionController,
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // VIN / Serial*
                  _buildFormField(
                    FormTextField(
                      label: 'VIN / Serial',
                      placeholder: 'Enter VIN / Serial',
                      controller: _vinSerialController,
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // License Plate*
                  _buildFormField(
                    FormTextField(
                      label: 'License Plate',
                      placeholder: 'Enter License Plate',
                      controller: _licensePlateController,
                      isRequired: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Condition*
                  _buildFormField(
                    FormDropdownField(
                      label: 'Condition',
                      placeholder: 'Select Condition',
                      selectedValue: _selectedCondition,
                      items: _dropdownController.getConditionNames().toSet().toList(),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          _selectedCondition = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // License Photo (Single)
                  _buildFormField(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'License Photo',
                          style: TextStyle(
                            fontSize: 14,
                            color: mainTextColor,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFE5E5EA),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedPhoto != null
                                      ? _selectedPhoto!.path.split('/').last
                                      : 'no file selected',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _selectedPhoto != null
                                        ? mainTextColor
                                        : lightGray,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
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
                                            if (_selectedPhoto != null)
                                              ListTile(
                                                leading: const Icon(Icons.delete, color: Colors.red),
                                                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                                                onTap: () {
                                                  Navigator.pop(context);
                                                  _removeImage();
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
                                  'Choose File',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: primary,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'BricolageGrotesque',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedPhoto != null) ...[
                          const SizedBox(height: 12),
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
                                _selectedPhoto!,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Velavu Tag ID*
                  _buildFormField(
                    FormDropdownField(
                      label: 'Velavu Tag ID',
                      placeholder: 'Select Velavu Tag ID',
                      selectedValue: _selectedVelavuTagId,
                      items: _dropdownController.getTagMasterNames().toSet().toList(),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          _selectedVelavuTagId = value;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Assigned Company* (moved from where Condition was)
                  _buildFormField(
                    FormDropdownField(
                      label: 'Assigned Company',
                      placeholder: 'Select Assigned Company',
                      selectedValue: _selectedCompany,
                      items: _dropdownController.getCompanyNames().toSet().toList(),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          _selectedCompany = value;
                          // Clear dates and errors when company is cleared
                          if (value == null || value.isEmpty) {
                            _selectedPickUpDate = null;
                            _selectedAnticipatedReturnDate = null;
                            _pickUpDateError = null;
                            _anticipatedReturnDateError = null;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Custodian* (required text field after Company)
                  _buildFormField(
                    FormTextField(
                      label: 'Custodian',
                      placeholder: 'Enter Custodian',
                      controller: _custodianController,
                      isRequired: true,
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Delivery Notes
                  _buildFormField(
                    FormTextField(
                      label: 'Delivery Notes',
                      placeholder: 'Enter Delivery Notes',
                      controller: _deliveryNotesController,
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Pick Up Date* (Rental Date)
                  _buildFormField(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormDateField(
                          label: 'Pick Up Date',
                          selectedDate: _formatDate(_selectedPickUpDate),
                          onTap: _selectPickUpDate,
                          isRequired: true,
                        ),
                        if (_pickUpDateError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _pickUpDateError!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Anticipated Return Date (optional)
                  _buildFormField(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormDateField(
                          label: 'Anticipated Return Date',
                          selectedDate: _formatDate(_selectedAnticipatedReturnDate),
                          onTap: _selectAnticipatedReturnDate,
                          isRequired: false,
                        ),
                        if (_anticipatedReturnDateError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _anticipatedReturnDateError!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Save button
                  Obx(() => SizedBox(
                        width: double.infinity,
                        child: FormSubmitButton(
                          text:  'Save',
                          onPressed: _submitForm,
                          isLoading: _isSubmitting.value,
                        ),
                      )),
                ],
              ),
            ),
          );
        }),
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
