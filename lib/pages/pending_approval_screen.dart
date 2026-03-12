import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../controllers/approval_controller.dart';
import '../api/models/approval_models.dart';


class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({Key? key}) : super(key: key);

  @override
  _PendingApprovalScreenState createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  final ApprovalController controller = Get.put(ApprovalController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          "Pending Approval Request",
          style: TextStyle(
            fontSize: 20,
            color: appBarTextColor,
            fontWeight: FontWeight.bold,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
      body: SafeArea(child: _buildContent()),
    );
  }

  Widget _buildContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildLoadingState();
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return _buildErrorState();
      }

      if (controller.approvalItems.isEmpty) {
        return _buildEmptyState();
      }

      return _buildApprovalList();
    });
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: primary),
          const SizedBox(height: 20),
          Text(
            'Loading pending approvals...',
            style: TextStyle(
              fontSize: 16,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 20),
          Text(
            'Error Loading Data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            controller.errorMessage.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: lightTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: controller.loadPendingApprovals,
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(60),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 60,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Pending Approvals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'All approvals have been processed',
            style: TextStyle(
              fontSize: 14,
              color: lightTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalList() {
    return RefreshIndicator(
      onRefresh: controller.refreshApprovals,
      color: primary,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: controller.approvalItems.length,
        itemBuilder: (context, index) {
          final item = controller.approvalItems[index];
          return _buildApprovalCard(item);
        },
      ),
    );
  }

  Widget _buildApprovalCard(ApprovalItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          _navigateToSubmissionDetail(item);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.formattedLogType ?? 'Unknown Type',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.formattedStatus ?? 'Pending',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: white,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Requested by: ${item.requester ?? 'Unknown'}',
                style: TextStyle(
                  fontSize: 14,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: lightGray),
                  const SizedBox(width: 4),
                  Text(
                    item.formattedDate ?? 'Unknown Date',
                    style: TextStyle(
                      fontSize: 12,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.business, size: 16, color: lightGray),
                  const SizedBox(width: 4),
                  Text(
                    item.department ?? 'N/A',
                    style: TextStyle(
                      fontSize: 12,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              ),
              if (item.unit != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: lightGray),
                    const SizedBox(width: 4),
                    Text(
                      item.unit!,
                      style: TextStyle(
                        fontSize: 12,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: lightGray),
                  const SizedBox(width: 4),
                  Text(
                    'Approver: ${item.approver ?? 'N/A'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: lightGray,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const Spacer(),
                  if (item.totalHours != null) ...[
                    Icon(Icons.schedule, size: 16, color: lightGray),
                    const SizedBox(width: 4),
                    Text(
                      '${item.totalHours!.toStringAsFixed(1)}h',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                  if (item.totalHeadCount != null) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.people, size: 16, color: lightGray),
                    const SizedBox(width: 4),
                    Text(
                      '${item.totalHeadCount!.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: primary,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToSubmissionDetail(ApprovalItem item) {
    if (item.id == null) {
      Get.snackbar(
        'Error',
        'No ID available for this item',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Map the type to submission type
    String submissionType;
    switch (item.type?.toLowerCase()) {
      case 'timeontools':
        submissionType = 'TOT';
        break;
      case 'TimeOnTools':
        submissionType = 'TOT';
        break;
      case 'override':
        submissionType = 'Override';
        break;
      case 'wrr':
        submissionType = 'WRR';
        break;

        case 'WeldingRodRecord':
        submissionType = 'WRR';
        break;
      default:
        submissionType = 'Override'; // Default fallback
    }

   
  }
}
