import 'package:get/get.dart';
import 'package:eztrak_training_platform/api/api_service.dart';
import 'package:eztrak_training_platform/api/models/approval_models.dart';

class ApprovalController extends GetxController {
  final ApiService _apiService = ApiService();
  
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<ApprovalItem> approvalItems = <ApprovalItem>[].obs;
  final Rx<ApprovalMeta?> meta = Rx<ApprovalMeta?>(null);

  @override
  void onInit() {
    super.onInit();
    loadPendingApprovals();
  }

  /// Load pending approvals
  Future<void> loadPendingApprovals() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      print('🔄 Loading pending approvals...');
      final response = await _apiService.getPendingApprovals();

      if (response.success && response.data != null) {
        print('✅ Pending approvals loaded successfully!');
        print('📊 Total approval items: ${response.data!.length}');
        
        // Print each approval item
        for (int i = 0; i < response.data!.length; i++) {
          final item = response.data![i];
          print('📋 Approval Item ${i + 1}:');
          print('   ID: ${item.id}');
          print('   Type: ${item.formattedLogType}');
          print('   Requester: ${item.requester}');
          print('   Department: ${item.department}');
          print('   Unit: ${item.unit}');
          print('   Total Hours: ${item.totalHours}');
          print('   Total Head Count: ${item.totalHeadCount}');
          print('   Approver: ${item.approver}');
          print('   Date: ${item.formattedDate}');
          print('   ---');
        }

        approvalItems.value = response.data!;
        isLoading.value = false;
      } else {
        print('❌ Failed to load pending approvals: ${response.error}');
        errorMessage.value = response.error ?? 'Failed to load pending approvals';
        isLoading.value = false;
      }
    } catch (e) {
      print('💥 Get pending approvals error: $e');
      errorMessage.value = 'Error loading pending approvals: $e';
      isLoading.value = false;
    }
  }

  /// Refresh approvals
  Future<void> refreshApprovals() async {
    await loadPendingApprovals();
  }

  /// Clear error message
  void clearError() {
    errorMessage.value = '';
  }

  /// Get approval items count
  int get approvalItemsCount => approvalItems.length;

  /// Check if there are any pending approvals
  bool get hasPendingApprovals => approvalItems.isNotEmpty;
}
