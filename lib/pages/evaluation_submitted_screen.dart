import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'main_screen.dart';

class EvaluationSubmittedScreen extends StatelessWidget {
  const EvaluationSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= 600;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: lightBackground,
        elevation: 0,
        leading: const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 32 : 20,
            24,
            isTablet ? 32 : 20,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              _buildSuccessIcon(isTablet),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Evaluation Submitted Successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 20 : 18,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildDetailCard(isTablet),
              const SizedBox(height: 24),
              _buildActionButton(
                context,
                label: 'View Submitted Record',
                onPressed: () {
                  // TODO: navigate to submitted record details.
                },
              ),
              const SizedBox(height: 10),
              _buildActionButton(
                context,
                label: 'Email Report',
                onPressed: () {
                  // TODO: trigger email report flow.
                },
              ),
              const SizedBox(height: 10),
              _buildActionButton(
                context,
                label: 'Return to Calendar',
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const MainScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon(bool isTablet) {
    final double size = isTablet ? 120 : 96;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFE0F8E6),
        ),
        child: Center(
          child: Icon(
            Icons.check_circle,
            size: size * 0.55,
            color: const Color(0xFF3E9B5C),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildRow('Employee Name', 'John Smith'),
          const Divider(height: 1, color: Color(0xFFE5E5EA)),
          _buildRow('Evaluation Title', 'Valve Verification'),
          const Divider(height: 1, color: Color(0xFFE5E5EA)),
          _buildRow('Result', 'Pass'),
          const Divider(height: 1, color: Color(0xFFE5E5EA)),
          _buildRow('Submission Date and Time', '04/05/2025 - 11:30AM'),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3E9B5C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: white,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
    );
  }
}

