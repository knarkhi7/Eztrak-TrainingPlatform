import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'evaluation_summary_screen.dart';

class EvaluationChecklistScreen extends StatefulWidget {
  const EvaluationChecklistScreen({super.key});

  @override
  State<EvaluationChecklistScreen> createState() => _EvaluationChecklistScreenState();
}

class _EvaluationChecklistScreenState extends State<EvaluationChecklistScreen> {
  final List<String> _items = const [
    'Review assigned work order, asset ID and location before starting',
    'Confirm required PPE, tools and device are present and ready',
    'Verify jobsite is safe to access and free of immediate hazards',
    'Locate the correct valve and confirm asset tag or ID matches assignment',
    'Inspect visible condition of valve, box, cover and surrounding area',
    'Confirm valve is accessible and note any obstruction, damage or abnormal condition',
    'Capture required photos, notes and checklist responses in the app',
    'Close out the evaluation by recording final status and any follow-up needed',
  ];

  late List<bool> _checked;

  @override
  void initState() {
    super.initState();
    _checked = List<bool>.filled(_items.length, false);
    // Example: mark second item checked as in screenshot.
    if (_items.length > 1) {
      _checked[1] = true;
    }
  }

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
          'Evaluation Checklist',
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
              _buildChecklistCard(isTablet),
              const Spacer(),
              _buildBottomButton(isTablet, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChecklistCard(bool isTablet) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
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
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE5E5EA)),
        itemBuilder: (context, index) {
          final title = _items[index];
          final checked = _checked[index];
          return InkWell(
            onTap: () {
              setState(() {
                _checked[index] = !checked;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Checkbox(
                    value: checked,
                    onChanged: (value) {
                      setState(() {
                        _checked[index] = value ?? false;
                      });
                    },
                    activeColor: const Color(0xFF3E9B5C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: isTablet ? 14 : 13,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: lightTextColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        },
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
              builder: (_) => const EvaluationSummaryScreen(),
            ),
          );
        },
        child: Text(
          'Evaluation Complete',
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

