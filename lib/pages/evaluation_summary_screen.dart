import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'acknowledgment_screen.dart';

class EvaluationSummaryScreen extends StatefulWidget {
  const EvaluationSummaryScreen({super.key});

  @override
  State<EvaluationSummaryScreen> createState() => _EvaluationSummaryScreenState();
}

class _EvaluationSummaryScreenState extends State<EvaluationSummaryScreen> {
  String _result = 'Pass';
  bool _reEvaluationRequired = false;
  DateTime? _followUpDate;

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
          'Evaluation Summary',
          style: TextStyle(
            color: mainTextColor,
            fontSize: isTablet ? 20 : 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 24 : 16,
            8,
            isTablet ? 24 : 16,
            80,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSection(
                title: 'Passed',
                items: const [
                  'Review assigned work order, asset ID and location before starting',
                  'Confirm required PPE, tools and device are present and ready',
                  'Verify jobsite is safe to access and free of immediate hazards',
                ],
              ),
              const SizedBox(height: 8),
              _buildSection(
                title: 'Needs Improvement',
                items: const [
                  'Locate the correct valve and confirm asset tag or ID matches assignment',
                  'Inspect visible condition of valve, box, cover and surrounding area',
                  'Confirm valve is accessible and note any obstruction, damage or abnormal condition',
                ],
              ),
              const SizedBox(height: 8),
              _buildSection(
                title: 'Failed',
                items: const [
                  'Capture required photos, notes and checklist responses in the app',
                ],
              ),
              const SizedBox(height: 8),
              _buildSection(
                title: 'Not Observed',
                items: const [
                  'Close out the evaluation by recording final status and any follow-up needed',
                ],
              ),
              const SizedBox(height: 8),
              _buildNoteSection(isTablet),
              const SizedBox(height: 8),
              _buildAttachmentsSection(isTablet),
              const SizedBox(height: 8),
              _buildResultForm(isTablet),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 24 : 16,
            0,
            isTablet ? 24 : 16,
            16,
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3E9B5C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                // TODO: submit evaluation summary to backend.
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AcknowledgmentScreen(),
                  ),
                );
              },
              child: Text(
                'Submit',
                style: TextStyle(
                  fontSize: isTablet ? 16 : 15,
                  fontWeight: FontWeight.w600,
                  color: white,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<String> items}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 6),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ',
                      style: TextStyle(fontSize: 13, color: mainTextColor)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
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

  Widget _buildNoteSection(bool isTablet) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Note',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE5E5EA),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Lorem ipsum dolor, sit amet consectetur adipisicing elit. Similique, dicta!',
              style: TextStyle(
                fontSize: isTablet ? 13 : 12,
                color: darkGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsSection(bool isTablet) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attachments',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              5,
              (index) => Container(
                width: isTablet ? 90 : 80,
                height: isTablet ? 60 : 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/logo.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultForm(bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Result',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: _result,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF2F2F7),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'Pass', child: Text('Pass')),
              DropdownMenuItem(value: 'Fail', child: Text('Fail')),
            ],
            onChanged: (val) {
              if (val == null) return;
              setState(() => _result = val);
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Comment',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            maxLines: 3,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF2F2F7),
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Re-evaluation Required',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: true,
                  groupValue: _reEvaluationRequired,
                  onChanged: (val) {
                    setState(() => _reEvaluationRequired = val ?? false);
                  },
                  title: const Text(
                    'Yes',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: false,
                  groupValue: _reEvaluationRequired,
                  onChanged: (val) {
                    setState(() => _reEvaluationRequired = val ?? false);
                  },
                  title: const Text(
                    'No',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Follow-up Date (If Needed)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _followUpDate ?? now,
                firstDate: now,
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) {
                setState(() => _followUpDate = picked);
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF2F2F7),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
              child: Text(
                _followUpDate != null
                    ? '${_followUpDate!.day.toString().padLeft(2, '0')}/${_followUpDate!.month.toString().padLeft(2, '0')}/${_followUpDate!.year}'
                    : '12/03/2026',
                style: TextStyle(
                  fontSize: 13,
                  color: darkGray,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

