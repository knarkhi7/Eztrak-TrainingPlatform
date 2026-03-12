import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'evaluation_checklist_screen.dart';

class ScanEmployeeData {
  final String employeeId;
  final String employeeName;
  final String companyName;

  const ScanEmployeeData({
    required this.employeeId,
    required this.employeeName,
    required this.companyName,
  });
}

class ScanDetailScreen extends StatelessWidget {
  final ScanEmployeeData data;

  const ScanDetailScreen({super.key, required this.data});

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
          'Scan Detail',
          style: TextStyle(
            color: mainTextColor,
            fontSize: isTablet ? 20 : 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 32 : 20,
            0,
            isTablet ? 32 : 20,
            20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBanner(isTablet),
              const SizedBox(height: 12),
              _buildDetailCard(isTablet),
              const Spacer(),
              _buildBottomButton(isTablet, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBanner(bool isTablet) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF3E9B5C),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            color: white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Please verify employee information before starting the evaluation.',
              style: TextStyle(
                fontSize: isTablet ? 14 : 13,
                color: white,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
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
              width: isTablet ? 110 : 96,
              height: isTablet ? 110 : 96,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          _buildRow('Employee ID', data.employeeId),
          _buildRow('Employee Name', data.employeeName),
          _buildRow('Company Name', data.companyName),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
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
              style: const TextStyle(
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
              builder: (_) => const EvaluationChecklistScreen(),
            ),
          );
        },
        child: Text(
          'Start Evaluation',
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
}

