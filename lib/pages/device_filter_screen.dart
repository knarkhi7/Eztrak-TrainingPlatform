import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../controllers/filter_controller.dart';
import '../controllers/dropdown_controller.dart';
import '../controllers/device_controller.dart';
// import '../api/models/response_models.dart'; // Commented out - not needed as Owner filter is commented

class DeviceFilterScreen extends StatefulWidget {
  const DeviceFilterScreen({Key? key}) : super(key: key);

  @override
  State<DeviceFilterScreen> createState() => _DeviceFilterScreenState();
}

class _DeviceFilterScreenState extends State<DeviceFilterScreen> {
  final FilterController _filterController = Get.find<FilterController>();
  final DropdownController _dropdownController = Get.find<DropdownController>();
  final TextEditingController _keywordController = TextEditingController();
  // Owner-related fields commented out as Owner filter is not required
  // final RxList<String> _owners = <String>[].obs;
  // final RxList<Select2Item> _ownerItems = <Select2Item>[].obs;
  // final RxBool _isLoadingOwners = false.obs;

  @override
  void initState() {
    super.initState();
    _keywordController.text = _filterController.keyword.value;
    // Owner loading commented out as Owner filter is not required
    // _loadOwnersIfCompanySelected();
  }

  // Owner loading method commented out as Owner filter is not required
  // Future<void> _loadOwnersIfCompanySelected() async {
  //   final selectedCompany = _filterController.selectedCompany.value;
  //   if (selectedCompany != null && selectedCompany.isNotEmpty) {
  //     final companyId = _dropdownController.companies
  //         .firstWhereOrNull((c) => c.text == selectedCompany)
  //         ?.id;
  //     if (companyId != null) {
  //       await _loadOwners(int.tryParse(companyId) ?? 0);
  //       // Restore owner ID if owner is already selected
  //       final selectedOwner = _filterController.selectedOwner.value;
  //       if (selectedOwner != null && selectedOwner.isNotEmpty) {
  //         final ownerItem = _ownerItems.firstWhereOrNull(
  //           (o) => o.text == selectedOwner,
  //         );
  //         _filterController.selectedOwnerId.value = ownerItem != null
  //             ? int.tryParse(ownerItem.id)
  //             : null;
  //       }
  //     }
  //   }
  // }

  // Owner loading method commented out as Owner filter is not required
  // Future<void> _loadOwners(int companyId) async {
  //   _isLoadingOwners.value = true;
  //   try {
  //     final contacts = await _dropdownController.getCompanyContacts(companyId);
  //     _ownerItems.value = contacts;
  //     _owners.value = contacts.map((c) => c.text).toList();
  //   } catch (e) {
  //     _ownerItems.value = [];
  //     _owners.value = [];
  //   } finally {
  //     _isLoadingOwners.value = false;
  //   }
  // }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  void _handleSearch() {
    _filterController.keyword.value = _keywordController.text.trim();
    _filterController.applyFilters();
    Get.back();
    // Trigger device reload with filters
    final deviceController = Get.find<DeviceController>();
    final filterParams = _filterController.buildFilterParams();
    deviceController.loadTrackingDevices(filters: filterParams);
  }

  void _handleClear() {
    _filterController.clearFilters();
    _keywordController.clear();
    setState(() {});
    // Reload devices without filters
    final deviceController = Get.find<DeviceController>();
    deviceController.loadTrackingDevices();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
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
                    'Filter',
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
            // Filter fields
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(20),
                children: [
                  // Keyword field
                  _buildTextField('Keyword', _keywordController),
                  const SizedBox(height: 16),
                  // Supplier dropdown
                  Obx(
                    () => _buildDropdown(
                      'Select Supplier',
                      _filterController.selectedSupplier.value,
                      _dropdownController.getSupplierNames(),
                      (value) =>
                          _filterController.selectedSupplier.value = value,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Company dropdown
                  Obx(
                    () => _buildDropdown(
                      'Select Company',
                      _filterController.selectedCompany.value,
                      _dropdownController.getCompanyNames(),
                      (value) {
                        _filterController.selectedCompany.value = value;
                        // Owner loading logic commented out as Owner filter is not required
                        // _filterController.selectedOwner.value = null;
                        // _filterController.selectedOwnerId.value = null;
                        // if (value != null && value.isNotEmpty) {
                        //   final companyId = _dropdownController.companies
                        //       .firstWhereOrNull((c) => c.text == value)
                        //       ?.id;
                        //   if (companyId != null) {
                        //     await _loadOwners(int.tryParse(companyId) ?? 0);
                        //   }
                        // } else {
                        //   _ownerItems.value = [];
                        //   _owners.value = [];
                        // }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Status dropdown
                  Obx(
                    () => _buildDropdown(
                      'Status',
                      _filterController.selectedStatus.value,
                      const ['Active', 'Inactive', 'All'],
                      (value) {
                        _filterController.selectedStatus.value = value;
                        _filterController.statusData(value);
                      },
                    ),
                  ),
                  // ========== COMMENTED OUT FILTERS - NOT REQUIRED AS OF NOW ==========
                  // // Manufacturer dropdown
                  // Obx(
                  //   () => _buildDropdown(
                  //     'Select Manufacturer',
                  //     _filterController.selectedManufacturer.value,
                  //     _dropdownController.getManufacturerNames(),
                  //     (value) =>
                  //         _filterController.selectedManufacturer.value = value,
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  // // Equipment dropdown
                  // Obx(
                  //   () => _buildDropdown(
                  //     'Select Equipment',
                  //     _filterController.selectedEquipment.value,
                  //     _dropdownController.getEquipmentNames(),
                  //     (value) =>
                  //         _filterController.selectedEquipment.value = value,
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  // // Owner dropdown
                  // Obx(
                  //   () => _buildDropdown(
                  //     _isLoadingOwners.value ? 'Loading...' : 'Select Owner',
                  //     _filterController.selectedOwner.value,
                  //     _owners,
                  //     (value) {
                  //       _filterController.selectedOwner.value = value;
                  //       // Store owner ID
                  //       if (value != null && value.isNotEmpty) {
                  //         final ownerItem = _ownerItems.firstWhereOrNull(
                  //           (o) => o.text == value,
                  //         );
                  //         _filterController.selectedOwnerId.value =
                  //             ownerItem != null
                  //             ? int.tryParse(ownerItem.id)
                  //             : null;
                  //       } else {
                  //         _filterController.selectedOwnerId.value = null;
                  //       }
                  //     },
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  // // Condition dropdown
                  // Obx(
                  //   () => _buildDropdown(
                  //     'Select Condition',
                  //     _filterController.selectedCondition.value,
                  //     _dropdownController.getConditionNames(),
                  //     (value) =>
                  //         _filterController.selectedCondition.value = value,
                  //   ),
                  // ),
                  // const SizedBox(height: 16),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            // Buttons at the bottom
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(child: _buildClearButton()),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: _buildSearchButton()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String placeholder, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      style: TextStyle(
        fontSize: 14,
        color: mainTextColor,
        fontWeight: FontWeight.w400,
        fontFamily: 'BricolageGrotesque',
      ),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: TextStyle(
          fontSize: 14,
          color: lightGray,
          fontWeight: FontWeight.w400,
          fontFamily: 'BricolageGrotesque',
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        filled: true,
        fillColor: white,
      ),
    );
  }

  Widget _buildDropdown(
    String placeholder,
    String? selectedValue,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: 14,
        color: mainTextColor,
        fontWeight: FontWeight.w400,
        fontFamily: 'BricolageGrotesque',
      ),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: TextStyle(
          fontSize: 14,
          color: lightGray,
          fontWeight: FontWeight.w400,
          fontFamily: 'BricolageGrotesque',
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        filled: true,
        fillColor: white,
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14,
              color: mainTextColor,
              fontWeight: FontWeight.w400,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        );
      }).toList(),
      selectedItemBuilder: (context) {
        return items.map((item) {
          return Text(
            item,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14,
              color: mainTextColor,
              fontWeight: FontWeight.w400,
              fontFamily: 'BricolageGrotesque',
            ),
          );
        }).toList();
      },
    );
  }

  Widget _buildClearButton() {
    return OutlinedButton(
      onPressed: _handleClear,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: primary, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(
        'Clear',
        style: TextStyle(
          fontSize: 14,
          color: primary,
          fontWeight: FontWeight.w600,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }

  Widget _buildSearchButton() {
    return ElevatedButton(
      onPressed: _handleSearch,
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(
        'Search',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }
}
