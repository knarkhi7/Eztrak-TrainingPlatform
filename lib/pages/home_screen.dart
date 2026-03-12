import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'evaluation_detail_screen.dart';

/// Responsive Home screen that mirrors the provided design.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= 600;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: lightBackground,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Home',
          style: TextStyle(
            color: mainTextColor,
            fontSize: isTablet ? 22 : 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: mainTextColor,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = isTablet ? 32.0 : 20.0;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DateSelectorRow(isTablet: isTablet),
                  const SizedBox(height: 20),
                  _StatusSummaryRow(isTablet: isTablet),
                  const SizedBox(height: 24),
                  Text(
                    'Thursday, April 5',
                    style: TextStyle(
                      fontSize: isTablet ? 18 : 16,
                      fontWeight: FontWeight.w600,
                      color: lightTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _AppointmentCard(
                    isTablet: isTablet,
                    imageProvider: const AssetImage('assets/images/logo.png'),
                    title: 'Valve Verification',
                    personName: 'John Smith',
                    company: 'ABC Contracting',
                    time: '01:00 PM',
                    isCompleted: false,
                    onTap: () {
                      final detail = EvaluationDetailData(
                        employeeId: 'JS-1985',
                        employeeName: 'John Smith',
                        companyName: 'ABC Contracting',
                        workLocation: '123 Main Street,\nPasadena, CA 91104',
                        taskName: 'Valve Verification',
                        taskId: 'VV-12548',
                        evaluationType: 'Official',
                        evaluatorName: 'Kevin Parker',
                        scheduledDate: 'April 5, 2025',
                        scheduledStartTime: '01:00 AM',
                        status: 'Not Started',
                        checklistItems: const [
                          'Review assigned work order, asset ID and location before starting',
                          'Confirm required PPE, tools and device are present and ready',
                          'Verify jobsite is safe to access and free of immediate hazards',
                          'Locate the correct valve and confirm asset tag or ID matches assignment',
                          'Inspect visible condition of valve, box, cover and surrounding area',
                          'Confirm valve is accessible and note any obstruction, damage or abnormal condition',
                          'Capture required photos, notes and checklist responses in the app',
                          'Close out the evaluation by recording final status and any follow-up needed',
                        ],
                      );

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EvaluationDetailScreen(data: detail),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _AppointmentCard(
                    isTablet: isTablet,
                    imageProvider: const AssetImage('assets/images/logo.png'),
                    title: 'Valve Verification',
                    personName: 'Lisa Martinez',
                    company: 'XYZ Services',
                    time: '10:00 AM',
                    isCompleted: true,
                    onTap: () {
                      final detail = EvaluationDetailData(
                        employeeId: 'LM-2040',
                        employeeName: 'Lisa Martinez',
                        companyName: 'XYZ Services',
                        workLocation: '456 Industrial Way,\nLos Angeles, CA 90001',
                        taskName: 'Valve Verification',
                        taskId: 'VV-12549',
                        evaluationType: 'Official',
                        evaluatorName: 'Kevin Parker',
                        scheduledDate: 'April 5, 2025',
                        scheduledStartTime: '10:00 AM',
                        status: 'Completed',
                        checklistItems: const [
                          'Review assigned work order, asset ID and location before starting',
                          'Confirm required PPE, tools and device are present and ready',
                          'Verify jobsite is safe to access and free of immediate hazards',
                          'Locate the correct valve and confirm asset tag or ID matches assignment',
                          'Inspect visible condition of valve, box, cover and surrounding area',
                          'Confirm valve is accessible and note any obstruction, damage or abnormal condition',
                          'Capture required photos, notes and checklist responses in the app',
                          'Close out the evaluation by recording final status and any follow-up needed',
                        ],
                      );

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EvaluationDetailScreen(data: detail),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DateSelectorRow extends StatelessWidget {
  final bool isTablet;

  const _DateSelectorRow({required this.isTablet});

  @override
  Widget build(BuildContext context) {
    final chipWidth = isTablet ? 150.0 : 110.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _DateChip(
            label: 'Today',
            subLabel: '10',
            isSelected: true,
            width: chipWidth,
          ),
          const SizedBox(width: 12),
          _DateChip(
            label: 'April',
            subLabel: '15',
            isSelected: false,
            width: chipWidth,
          ),
          const SizedBox(width: 12),
          _DateChip(
            label: 'April',
            subLabel: '20',
            isSelected: false,
            width: chipWidth,
          ),
          const SizedBox(width: 12),
          _DateChip(
            label: 'April',
            subLabel: '25',
            isSelected: false,
            width: chipWidth,
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final String subLabel;
  final bool isSelected;
  final double width;

  const _DateChip({
    required this.label,
    required this.subLabel,
    required this.isSelected,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isSelected ? primary.withOpacity(0.6) : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? primary : lightTextColor,
              fontWeight: FontWeight.w500,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subLabel,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: mainTextColor,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummaryRow extends StatelessWidget {
  final bool isTablet;

  const _StatusSummaryRow({required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatusCard(
            icon: Icons.check_circle_outline,
            label: 'Completed',
            value: '1',
            accentColor: const Color(0xFF1FB774),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusCard(
            icon: Icons.event_note_outlined,
            label: 'Scheduled',
            value: '20',
            accentColor: const Color(0xFFFFCB66),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusCard(
            icon: Icons.block,
            label: 'Not Available',
            value: '2',
            accentColor: const Color(0xFFE84B4B),
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _StatusCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: lightTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final bool isTablet;
  final ImageProvider imageProvider;
  final String title;
  final String personName;
  final String company;
  final String time;
  final bool isCompleted;
  final VoidCallback onTap;

  const _AppointmentCard({
    required this.isTablet,
    required this.imageProvider,
    required this.title,
    required this.personName,
    required this.company,
    required this.time,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image(
                image: imageProvider,
                width: isTablet ? 70 : 64,
                height: isTablet ? 70 : 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 16,
                        color: lightTextColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: isTablet ? 16 : 15,
                            fontWeight: FontWeight.w600,
                            color: mainTextColor,
                            fontFamily: 'BricolageGrotesque',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14,
                        color: lightTextColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          personName,
                          style: TextStyle(
                            fontSize: 13,
                            color: mainTextColor,
                            fontFamily: 'BricolageGrotesque',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.apartment_outlined,
                        size: 14,
                        color: lightTextColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          company,
                          style: TextStyle(
                            fontSize: 12,
                            color: lightTextColor,
                            fontFamily: 'BricolageGrotesque',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: lightTextColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12,
                          color: mainTextColor,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            isCompleted
                ? Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1FB774),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 16,
                      color: white,
                    ),
                  )
                : Icon(
                    Icons.chevron_right,
                    color: lightTextColor,
                  ),
          ],
          ),
        ),
      ),
    );
  }
}

