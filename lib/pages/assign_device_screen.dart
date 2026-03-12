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

class AssignDeviceScreen extends StatefulWidget {
  final TrackingDevice device;

  const AssignDeviceScreen({Key? key, required this.device}) : super(key: key);

  @override
  State<AssignDeviceScreen> createState() => _AssignDeviceScreenState();
}

class _AssignDeviceScreenState extends State<AssignDeviceScreen> {
  final DropdownController _dropdownController = Get.find<DropdownController>();
  final DeviceController _deviceController = Get.find<DeviceController>();
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool _isSubmitting = false.obs;

  // Form controllers
  String? _selectedCompany;
  String? _selectedOwner;
  DateTime? _selectedAssignDate;
  DateTime? _selectedExpectedReturnDate;
  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _custodianController = TextEditingController();
  String? _selectedCondition;
  String? _selectedVelavuTagId;
  List<File> _selectedPhotos = []; // Multiple photos
  final TextEditingController _notesController = TextEditingController();

  // Owner list (depends on selected company)
  final RxList<String> _owners = <String>[].obs;
  final RxList<Select2Item> _ownerItems = <Select2Item>[].obs;
  final RxBool _isLoadingOwners = false.obs;

  @override
  void initState() {
    super.initState();
    // Pre-fill values from device if available
    if (widget.device.custodian != null) {
      _custodianController.text = widget.device.custodian!;
    } else if (widget.device.owner != null) {
      _custodianController.text = widget.device.owner!;
    }
    if (widget.device.condition != null) {
      _selectedCondition = widget.device.condition?.name;
    }
    if (widget.device.tagMaster != null) {
      _selectedVelavuTagId = widget.device.tagMaster?.tagId ?? 
                            widget.device.tagMaster?.select2Text;
    }
    // Pre-fill company and owner if available
    if (widget.device.company != null) {
      _selectedCompany = widget.device.company?.companyName;
      _loadOwnersIfCompanySelected();
    }
    if (widget.device.owner != null) {
      _selectedOwner = widget.device.owner;
    }
  }

  Future<void> _loadOwnersIfCompanySelected() async {
    final selectedCompany = _selectedCompany;
    if (selectedCompany != null && selectedCompany.isNotEmpty) {
      final companyId = _dropdownController.companies
          .firstWhereOrNull((c) => c.text == selectedCompany)
          ?.id;
      if (companyId != null) {
        // await _loadOwners(int.tryParse(companyId) ?? 0);
        // Owner will be restored when owners are loaded
      }
    }
  }

  Future<void> _loadOwners(int companyId) async {
    _isLoadingOwners.value = true;
    try {
      final contacts = await _dropdownController.getCompanyContacts(companyId);
      _ownerItems.value = contacts;
      _owners.value = contacts.map((c) => c.text).toList();

      // Validate selected owner - only keep it if it exists in the new list
      if (_selectedOwner != null && !_owners.contains(_selectedOwner)) {
        _selectedOwner = null;
      }
    } catch (e) {
      _ownerItems.value = [];
      _owners.value = [];
      _selectedOwner = null; // Clear owner if loading fails
    } finally {
      _isLoadingOwners.value = false;
    }
  }

  @override
  void dispose() {
    _mileageController.dispose();
    _custodianController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectAssignDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedAssignDate ?? today,
      firstDate: today.subtract(const Duration(days: 3)),
      lastDate: today,
    );

    if (picked != null) {
      setState(() {
        _selectedAssignDate = picked;
      });
    }
  }

  Future<void> _selectExpectedReturnDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final minDate = _selectedAssignDate != null
        ? DateTime(_selectedAssignDate!.year, _selectedAssignDate!.month, _selectedAssignDate!.day).add(const Duration(days: 1))
        : today;
    final effectiveFirstDate = minDate.isBefore(today) ? today : minDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpectedReturnDate ?? effectiveFirstDate,
      firstDate: effectiveFirstDate,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedExpectedReturnDate = picked;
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

    if (_selectedCompany == null) {
      Get.snackbar(
        'Error',
        'Please select a company',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // if (_selectedOwner == null) {
    //   Get.snackbar(
    //     'Error',
    //     'Please select an owner',
    //     snackPosition: SnackPosition.TOP,
    //     backgroundColor: Colors.red,
    //     colorText: Colors.white,
    //   );
    //   return;
    // }

    if (_selectedAssignDate == null) {
      Get.snackbar(
        'Error',
        'Please select an assign date',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final assignDateOnly = DateTime(_selectedAssignDate!.year, _selectedAssignDate!.month, _selectedAssignDate!.day);
    if (assignDateOnly.isAfter(today)) {
      Get.snackbar(
        'Error',
        'Pick Up Date cannot be a future date',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (assignDateOnly.isBefore(today.subtract(const Duration(days: 3)))) {
      Get.snackbar(
        'Error',
        'Pick Up Date cannot be more than 3 days in the past',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validate Anticipated Return Date when selected (optional): today or future, no past dates
    if (_selectedExpectedReturnDate != null) {
      final expectedReturnDateOnly = DateTime(_selectedExpectedReturnDate!.year, _selectedExpectedReturnDate!.month, _selectedExpectedReturnDate!.day);
      if (expectedReturnDateOnly.isBefore(today)) {
        Get.snackbar(
          'Error',
          'Anticipated Return Date cannot be a past date',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      if (!expectedReturnDateOnly.isAfter(assignDateOnly)) {
        Get.snackbar(
          'Error',
          'Anticipated Return Date must be after Pick Up Date',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    _isSubmitting.value = true;

    try {
      // Convert company and owner names to IDs
      final company = _dropdownController.companies.firstWhereOrNull(
        (c) => c.text == _selectedCompany,
      );
      final ownerItem = _ownerItems.firstWhereOrNull(
        (o) => o.text == _selectedOwner,
      );

      if (company == null) {
        Get.snackbar(
          'Error',
          'Invalid company selected',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        _isSubmitting.value = false;
        return;
      }

      // if (ownerItem == null) {
      //   Get.snackbar(
      //     'Error',
      //     'Invalid owner selected',
      //     snackPosition: SnackPosition.TOP,
      //     backgroundColor: Colors.red,
      //     colorText: Colors.white,
      //   );
      //   _isSubmitting.value = false;
      //   return;
      // }

      // Get Condition ID
      int? conditionId;
      if (_selectedCondition != null && _selectedCondition!.isNotEmpty) {
        final condition = _dropdownController.conditions
            .firstWhereOrNull((c) => c.name == _selectedCondition);
        conditionId = condition?.id;
      }

      // Get TagMaster ID
      int? tagMasterId;
      if (_selectedVelavuTagId != null && _selectedVelavuTagId!.isNotEmpty) {
        final tagMaster = _dropdownController.tagMasters
            .firstWhereOrNull((t) => t.name == _selectedVelavuTagId);
        tagMasterId = tagMaster?.id;
      }

      // Build request
      final request = TrackingAssignRequest(
        companyId: int.tryParse(company.id),
        // ownerId: int.tryParse(ownerItem.id),
        assignDate: _formatDateForAPI(_selectedAssignDate),
        expectedReturnDate: _formatDateForAPI(_selectedExpectedReturnDate),
        conditionId: conditionId,
        tagMasterId: tagMasterId,
        mileage: _mileageController.text.trim().isNotEmpty
            ? _mileageController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        photos: _selectedPhotos.isNotEmpty ? _selectedPhotos : null,
      );

      // Call API
      final response = await _apiService.assignTrackingDevice(
        widget.device.id,
        request,
      );

      if (response.success) {
        // Refresh device list
        await _deviceController.loadTrackingDevices();
        Get.back();
        Get.snackbar(
          'Success',
          'Device assigned successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          response.error ?? 'Failed to assign device',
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
                  bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Assign Device',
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
                      // Company
                      Obx(
                        () {
                          final companyNames = _dropdownController.getCompanyNames().toSet().toList();
                          // Validate selected value - ensure it exists exactly once in the list
                          final validCompany = (_selectedCompany != null && 
                              _selectedCompany!.isNotEmpty && 
                              companyNames.where((name) => name == _selectedCompany).length == 1)
                              ? _selectedCompany
                              : null;
                          
                          return FormDropdownField(
                            label: 'Company',
                            placeholder: 'Select Company',
                            selectedValue: validCompany,
                            items: companyNames,
                            isRequired: true,
                            onChanged: (value) async {
                              setState(() {
                                _selectedCompany = value;
                                _selectedOwner =
                                    null; // Clear owner when company changes
                              });
                              if (value != null && value.isNotEmpty) {
                                final companyId = _dropdownController.companies
                                    .firstWhereOrNull((c) => c.text == value)
                                    ?.id;
                                if (companyId != null) {
                                  //await _loadOwners(int.tryParse(companyId) ?? 0);
                                }
                              } else {
                                _ownerItems.value = [];
                                _owners.value = [];
                              }
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      // Owner
                      // Obx(() {
                      //   // Only show selected owner if it exists in the current list
                      //   final validOwner =
                      //       _selectedOwner != null &&
                      //           _owners.contains(_selectedOwner)
                      //       ? _selectedOwner
                      //       : null;
                      //
                      //   return FormDropdownField(
                      //     label: 'Owner',
                      //     placeholder: _isLoadingOwners.value
                      //         ? 'Loading...'
                      //         : 'Select Owner',
                      //     selectedValue: validOwner,
                      //     items: _owners,
                      //     isRequired: true,
                      //     onChanged: (value) {
                      //       setState(() {
                      //         _selectedOwner = value;
                      //       });
                      //     },
                      //   );
                      // }),
                      const SizedBox(height: 16),
                      // Custodian
                      FormTextField(
                        label: 'Custodian',
                        placeholder: 'Enter Custodian',
                        controller: _custodianController,
                      ),
                      const SizedBox(height: 16),
                      // Condition
                      Obx(() {
                        final conditionNames = _dropdownController.getConditionNames().toSet().toList();
                        // Validate selected value - ensure it exists exactly once in the list
                        final validCondition = (_selectedCondition != null &&
                            _selectedCondition!.isNotEmpty &&
                            conditionNames.where((name) => name == _selectedCondition).length == 1)
                            ? _selectedCondition
                            : null;

                        return FormDropdownField(
                          label: 'Condition',
                          placeholder: 'Select Condition',
                          selectedValue: validCondition,
                          isRequired: true,
                          items: conditionNames,
                          onChanged: (value) {
                            setState(() {
                              _selectedCondition = value;
                            });
                          },
                        );
                      }),
                      const SizedBox(height: 16),
                      // Velavu Tag ID
                      Obx(() {
                        final tagMasterNames = _dropdownController.getTagMasterNames().toSet().toList();
                        // Validate selected value - ensure it exists exactly once in the list
                        final validVelavuTagId = (_selectedVelavuTagId != null &&
                            _selectedVelavuTagId!.isNotEmpty &&
                            tagMasterNames.where((name) => name == _selectedVelavuTagId).length == 1)
                            ? _selectedVelavuTagId
                            : null;

                        return FormDropdownField(
                          label: 'Velavu Tag ID',
                          placeholder: 'Select Velavu Tag ID',
                          selectedValue: validVelavuTagId,
                          isRequired: true,
                          items: tagMasterNames,
                          onChanged: (value) {
                            setState(() {
                              _selectedVelavuTagId = value;
                            });
                          },
                        );
                      }),
                      const SizedBox(height: 16),
                      // Assign Date (Pick Up Date - today or up to 3 days back)
                      FormDateField(
                        label: 'Pick Up Date',
                        selectedDate: _formatDate(_selectedAssignDate),
                        isRequired: true,
                        onTap: _selectAssignDate,
                      ),
                      const SizedBox(height: 16),
                      // Anticipated Return Date (optional - today or future only)
                      FormDateField(
                        label: 'Anticipated Return Date',
                        selectedDate: _formatDate(_selectedExpectedReturnDate),
                        isRequired: false,
                        onTap: _selectExpectedReturnDate,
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
                        label: 'Assigned Notes',
                        placeholder: 'Enter Assigned Notes',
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
                  top: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Obx(
                    () => ElevatedButton(
                      onPressed: _isSubmitting.value ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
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
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  white,
                                ),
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
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
