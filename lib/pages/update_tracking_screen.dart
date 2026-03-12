import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/form_components.dart';
import '../widgets/common_app_bar.dart';
import '../api/models/response_models.dart';
import '../api/models/request_models.dart';
import '../api/api_service.dart';
import '../controllers/device_controller.dart';
import '../controllers/dropdown_controller.dart';
import '../widgets/network_image_widget.dart';
import '../api/api_constants.dart';
// import 'qr_scanner_screen.dart'; // Commented for future QR scanner functionality

class UpdateTrackingScreen extends StatefulWidget {
  final TrackingDevice device;

  const UpdateTrackingScreen({
    Key? key,
    required this.device,
  }) : super(key: key);

  @override
  State<UpdateTrackingScreen> createState() => _UpdateTrackingScreenState();
}

class _UpdateTrackingScreenState extends State<UpdateTrackingScreen> {
  final DropdownController _dropdownController = Get.find<DropdownController>();
  final DeviceController _deviceController = Get.find<DeviceController>();
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  final RxBool _isSubmitting = false.obs;
  final ImagePicker _imagePicker = ImagePicker();

  // Form controllers
  String? _selectedSupplier;
  String? _selectedManufacturer;
  final TextEditingController _equipmentDescriptionController = TextEditingController();
  final TextEditingController _vinSerialController = TextEditingController();
  final TextEditingController _licensePlateController = TextEditingController();
  String? _selectedVelavuTagId;
  String? _selectedCondition;
  File? _selectedPhoto; // Single photo for License Photo

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize text controllers with existing values
    _equipmentDescriptionController.text = widget.device.equipmentDescription ?? widget.device.attachedEquipment?.name ?? widget.device.deviceModel?.name ?? '';
    _vinSerialController.text = widget.device.vinSerial ?? '';
    _licensePlateController.text = widget.device.licensePlate ?? '';
    
    // Initialize dropdown values from device data
    _selectedSupplier = widget.device.supplier?.name;
    _selectedManufacturer = widget.device.manufacturer?.name;
    // Use tagMaster.tagId or tagMaster.select2Text if available, fallback to velavuTagId for backward compatibility
    _selectedVelavuTagId = widget.device.tagMaster?.tagId ?? 
                          widget.device.tagMaster?.select2Text ?? 
                          widget.device.velavuTagId;
    // Initialize condition name - will be matched by ID in _initializeForm() after conditions list loads
    // Condition ID mapping: Good=2, Fair=1, Poor=3
    _selectedCondition = widget.device.condition?.name;
  }

  void _initializeForm() {
    if (_isInitialized) return;
    
    // Ensure all values are set from device data
    // These are already set in initState, but ensure they're set here too
    if (_selectedSupplier == null) {
      _selectedSupplier = widget.device.supplier?.name;
    }
    if (_selectedManufacturer == null) {
      _selectedManufacturer = widget.device.manufacturer?.name;
    }
    
    // Ensure equipment description is set from device data
    if (_equipmentDescriptionController.text.isEmpty) {
      _equipmentDescriptionController.text = widget.device.equipmentDescription ?? 
          widget.device.attachedEquipment?.name ?? 
          widget.device.deviceModel?.name ?? '';
    }
    // Set Velavu Tag ID - ensure it's set from device data
    // Use tagMaster.tagId or tagMaster.select2Text if available, fallback to velavuTagId
    if (_selectedVelavuTagId == null || _selectedVelavuTagId!.isEmpty) {
      _selectedVelavuTagId = widget.device.tagMaster?.tagId ?? 
                            widget.device.tagMaster?.select2Text ?? 
                            widget.device.velavuTagId;
    }
    
    // Validate Velavu Tag ID against loaded tag masters
    final tagMasterNames = _dropdownController.getTagMasterNames();
    if (_selectedVelavuTagId != null && 
        _selectedVelavuTagId!.isNotEmpty && 
        !tagMasterNames.contains(_selectedVelavuTagId)) {
      // Value exists in device but not in dropdown - keep it anyway
      // User can see it even if not in current dropdown list
      print('⚠️ Velavu Tag ID "${_selectedVelavuTagId}" not found in tag masters list');
      print('Available tag masters: $tagMasterNames');
      print('Device tagMaster: ${widget.device.tagMaster?.tagId}, select2Text: ${widget.device.tagMaster?.select2Text}');
    }

    // Ensure text controllers have values
    if (_vinSerialController.text.isEmpty && widget.device.vinSerial != null) {
      _vinSerialController.text = widget.device.vinSerial!;
    }
    if (_licensePlateController.text.isEmpty && widget.device.licensePlate != null) {
      _licensePlateController.text = widget.device.licensePlate!;
    }
    
    // Set Condition - prioritize matching by ID from device
    if (_selectedCondition == null) {
      // First, try to find condition by ID from condition.id
      final conditionId = widget.device.condition?.id;
      if (conditionId != null) {
        // Find condition in dropdown list by ID to get the exact name
        final condition = _dropdownController.conditions
            .firstWhereOrNull((c) => c.id == conditionId);
        if (condition != null) {
          _selectedCondition = condition.name;
          print('✅ Found condition by ID ($conditionId): ${condition.name}');
        } else {
          // If not found by ID, fallback to name from device
          _selectedCondition = widget.device.condition?.name;
          print('⚠️ Condition ID ($conditionId) not found in dropdown, using name: $_selectedCondition');
        }
      } else {
        // No ID available, use name from device
        _selectedCondition = widget.device.condition?.name;
      }
    } else {
      // If already set, verify it exists in dropdown by ID
      final conditionId = widget.device.condition?.id;
      if (conditionId != null) {
        final condition = _dropdownController.conditions
            .firstWhereOrNull((c) => c.id == conditionId);
        if (condition != null && condition.name != _selectedCondition) {
          // Update to use the exact name from dropdown
          _selectedCondition = condition.name;
          print('✅ Updated condition name to match dropdown: $_selectedCondition');
        }
      }
    }

    // Trigger UI update
    if (mounted) {
      setState(() {});
    }

    _isInitialized = true;
  }

  @override
  void dispose() {
    _equipmentDescriptionController.dispose();
    _vinSerialController.dispose();
    _licensePlateController.dispose();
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

  String? _getPhotoUrl() {
    if (widget.device.photo != null && widget.device.photo!.isNotEmpty) {
      // Combine base URL with photo path
      final photoPath = widget.device.photo!.startsWith('/')
          ? widget.device.photo!
          : '/${widget.device.photo!}';
      return '${ApiConstants.base}$photoPath';
    }
    return null;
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

    // Validate required fields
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

    // if (_selectedVelavuTagId == null || _selectedVelavuTagId!.isEmpty) {
    //   Get.snackbar(
    //     'Error',
    //     'Velavu Tag ID is required',
    //     snackPosition: SnackPosition.TOP,
    //     backgroundColor: Colors.red,
    //     colorText: Colors.white,
    //   );
    //   return;
    // }

    _isSubmitting.value = true;

    try {
      // Convert names to IDs
      final supplier = _dropdownController.suppliers
          .firstWhereOrNull((s) => s.name == _selectedSupplier);
      final manufacturer = _dropdownController.manufacturers
          .firstWhereOrNull((m) => m.name == _selectedManufacturer);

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
      final request = TrackingUpdateRequest(
        id: widget.device.id,
        supplierId: supplier?.id,
        manufacturerId: manufacturer?.id,
        equipmentDescription: _equipmentDescriptionController.text.trim(),
        vinSerial: _vinSerialController.text.trim(),
        licensePlate: _licensePlateController.text.trim(),
        tagMasterId: tagMasterId,
        conditionId: conditionId,
        photo: _selectedPhoto,

      );

      // Call API
      final response = await _apiService.updateTrackingDevice(request);

      if (response.success) {
        // Refresh device list first
        await _deviceController.loadTrackingDevices();
        
        // Show success message
        // Get.snackbar(
        //   'Success',
        //   'Tracking device updated successfully',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        //   duration: const Duration(seconds: 2),
        // );
        
        // // Navigate back after a brief delay to show the snackbar
        // await Future.delayed(const Duration(seconds: 3));
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          response.error ?? 'Failed to update tracking device',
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
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: CommonAppBar(
        greeting: widget.device.equipmentDescription ?? widget.device.attachedEquipment?.name ?? widget.device.deviceModel?.name ?? 'Unknown Model',
        userName: 'Update Tracking',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Obx(() {
          // Check if critical dropdowns are still loading
          // Don't block on manufacturers and conditions if they timeout (they can fail)
          final isLoading = _dropdownController.isLoadingSuppliers.value ||
              _dropdownController.isLoadingEquipment.value;

          if (isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          // Initialize form values once dropdowns are loaded
          // Also re-initialize when tag masters finish loading (they load separately)
          if (!_isInitialized || 
              (!_dropdownController.isLoadingTagMasters.value && 
               _selectedVelavuTagId == null && 
               (widget.device.tagMaster?.tagId != null || widget.device.tagMaster?.select2Text != null || widget.device.velavuTagId != null))) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _initializeForm();
              }
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFormField(
                    FormDropdownField(
                      label: 'Supplier',
                      placeholder: 'Select Supplier',
                      selectedValue: _getValidValue(
                        _selectedSupplier,
                        _dropdownController.getSupplierNames(),
                      ),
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
                      selectedValue: _getValidValue(
                        _selectedManufacturer,
                        _dropdownController.getManufacturerNames(),
                      ),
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
                      selectedValue: _getValidValue(
                        _selectedCondition,
                        _dropdownController.getConditionNames(),
                      ),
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
                        // File picker container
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
                                      : (_getPhotoUrl() != null
                                          ? 'Current photo (tap to change)'
                                          : 'no file selected'),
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
                        // Show existing photo preview if available and no new photo selected
                        if (_getPhotoUrl() != null && _selectedPhoto == null) ...[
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
                              child: NetworkImageWidget(
                                imageUrl: _getPhotoUrl()!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 150,
                                borderRadius: BorderRadius.circular(8),
                                errorWidget: Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.broken_image_outlined,
                                        size: 40,
                                        color: lightGray,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Failed to load image',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: lightGray,
                                          fontFamily: 'BricolageGrotesque',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                placeholder: Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current Photo',
                            style: TextStyle(
                              fontSize: 12,
                              color: lightGray,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                        // Show newly selected photo preview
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
                          const SizedBox(height: 8),
                          Text(
                            'New Photo',
                            style: TextStyle(
                              fontSize: 12,
                              color: mainTextColor,
                              fontFamily: 'BricolageGrotesque',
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
                      selectedValue: _getValidValue(
                        _selectedVelavuTagId,
                        _dropdownController.getTagMasterNames(),
                      ),
                      items: _dropdownController.getTagMasterNames().toSet().toList(),
                      isRequired: false,
                      onChanged: (value) {
                        setState(() {
                          _selectedVelavuTagId = value;
                        });
                      },
                    ),
                  ),


                  const SizedBox(height: 24),
                  // Save button
                  Obx(() => SizedBox(
                    width: double.infinity,
                    child: FormSubmitButton(
                      text: _isSubmitting.value ? 'Saving...' : 'Save',
                      onPressed: _isSubmitting.value ? () {} : _submitForm,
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

  String? _getValidValue(String? value, List<String> items) {
    if (value == null) return null;
    // Remove duplicates from items list
    final uniqueItems = items.toSet().toList();
    // Check if value exists in items and appears only once
    final count = uniqueItems.where((item) => item == value).length;
    if (count == 1) {
      return value;
    }
    // If value doesn't exist or appears multiple times, return null to avoid dropdown error
    return null;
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

