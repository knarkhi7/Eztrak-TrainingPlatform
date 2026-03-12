import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'employee_barcode_scan_screen.dart';

class EvaluationDetailData {
  final String employeeId;
  final String employeeName;
  final String companyName;
  final String workLocation;
  final String taskName;
  final String taskId;
  final String evaluationType;
  final String evaluatorName;
  final String scheduledDate;
  final String scheduledStartTime;
  final String status;
  final List<String> checklistItems;

  const EvaluationDetailData({
    required this.employeeId,
    required this.employeeName,
    required this.companyName,
    required this.workLocation,
    required this.taskName,
    required this.taskId,
    required this.evaluationType,
    required this.evaluatorName,
    required this.scheduledDate,
    required this.scheduledStartTime,
    required this.status,
    required this.checklistItems,
  });
}

class EvaluationDetailScreen extends StatelessWidget {
  final EvaluationDetailData data;

  const EvaluationDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= 600;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: lightBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: mainTextColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          'Evaluation Detail',
          style: TextStyle(
            color: mainTextColor,
            fontSize: isTablet ? 22 : 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = isTablet ? 40.0 : 20.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderCard(isTablet),
                  const SizedBox(height: 16),
                  _buildDetailsSection(isTablet, context),
                  const SizedBox(height: 16),
                  _buildChecklistSection(isTablet, context),
                  const SizedBox(height: 24),
                  _buildBottomButton(isTablet, context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isTablet) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/logo.png',
              width: isTablet ? 120 : 100,
              height: isTablet ? 120 : 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Employee ID', data.employeeId),
          _buildInfoRow('Employee Name', data.employeeName),
          _buildInfoRow('Company Name', data.companyName),
          _buildInfoRow('Work Location', data.workLocation, isMultilineValue: true),
        ],
      ),
    );
  }

  Widget _buildDetailsSection(bool isTablet, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow('Task Name', data.taskName),
          _buildInfoRow('Task ID', data.taskId),
          _buildInfoRow('Evaluation Type', data.evaluationType),
          _buildInfoRow('Evaluator Name', data.evaluatorName),
          _buildInfoRow('Scheduled Date', data.scheduledDate),
          _buildInfoRow('Scheduled Start Time', data.scheduledStartTime),
          _buildInfoRow('Status', data.status),
        ],
      ),
    );
  }

  Widget _buildChecklistSection(bool isTablet, BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Assigned Checklist',
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          ...data.checklistItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontSize: 13, color: mainTextColor),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: bodyTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(bool isTablet, BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3E9B5C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const EmployeeBarcodeScanScreen(),
            ),
          );
        },
        child: Text(
          'Scan Employee Barcode',
          style: TextStyle(
            fontSize: isTablet ? 16 : 15,
            fontWeight: FontWeight.w600,
            color: white,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isMultilineValue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: isMultilineValue ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: lightTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

