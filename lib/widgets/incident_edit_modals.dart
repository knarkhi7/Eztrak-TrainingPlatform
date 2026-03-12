import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';

const _mobileBreakpoint = 600.0;

/// Common modal shell: header with icon + title + close, content, footer Cancel + Save.
Widget _modalShell({
  required BuildContext context,
  required String title,
  required IconData titleIcon,
  required Widget content,
  required VoidCallback onSave,
  bool isMobile = false,
}) {
  return Dialog(
    backgroundColor: white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: isMobile ? double.infinity : 520,
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
            child: Row(
              children: [
                Icon(titleIcon, size: 22, color: mainTextColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: mainTextColor, size: 22),
                  padding: const EdgeInsets.all(4),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, 16, isMobile ? 16 : 20, 16),
              child: content,
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 16 : 20, 14, isMobile ? 16 : 20, isMobile ? 20 : 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: white,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: darkGray,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: onSave,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: white,
                          fontFamily: 'BricolageGrotesque',
                        ),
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

InputDecoration _dropdownDecoration() {
  return InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: const Color(0xFFE5E5EA)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: primary, width: 2),
    ),
  );
}

// --- Edit Incident Details ---

class EditIncidentDetailsModal extends StatefulWidget {
  const EditIncidentDetailsModal({Key? key}) : super(key: key);

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const EditIncidentDetailsModal(),
    );
  }

  @override
  State<EditIncidentDetailsModal> createState() => _EditIncidentDetailsModalState();
}

class _EditIncidentDetailsModalState extends State<EditIncidentDetailsModal> {
  String _severity = 'High';
  String _perimeter = '3 Miles';
  final _icpController = TextEditingController(text: '123 Main St, City, ST 12345');

  @override
  void dispose() {
    _icpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < _mobileBreakpoint;
    return _modalShell(
      context: context,
      title: 'Edit Incident Details',
      titleIcon: Icons.edit_outlined,
      isMobile: isMobile,
      onSave: () => Navigator.of(context).pop(),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isMobile) ...[
            _label('Severity Level *', required: true),
            const SizedBox(height: 8),
            _severityDropdown(),
            const SizedBox(height: 16),
            _label('Discovery Perimeter *', required: true),
            const SizedBox(height: 8),
            _perimeterDropdown(),
            const SizedBox(height: 16),
            _label('ICP Location'),
            const SizedBox(height: 8),
            _icpField(),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Severity Level *', required: true),
                      const SizedBox(height: 8),
                      _severityDropdown(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Discovery Perimeter *', required: true),
                      const SizedBox(height: 8),
                      _perimeterDropdown(),
                    ],
                  ),
                ),
              ],
            ),
          if (!isMobile) ...[
            const SizedBox(height: 16),
            _label('ICP Location'),
            const SizedBox(height: 8),
            _icpField(),
          ],
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    if (!required || !text.endsWith(' *')) {
      return Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mainTextColor,
          fontFamily: 'BricolageGrotesque',
        ),
      );
    }
    final base = text.replaceFirst(' *', '');
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mainTextColor,
          fontFamily: 'BricolageGrotesque',
        ),
        children: [
          TextSpan(text: base),
          const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _severityDropdown() {
    return DropdownButtonFormField<String>(
      value: _severity,
      decoration: _dropdownDecoration(),
      icon: Icon(Icons.keyboard_arrow_down, color: primary),
      style: TextStyle(fontSize: 14, color: mainTextColor, fontFamily: 'BricolageGrotesque'),
      items: ['High', 'Medium', 'Low'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) => setState(() => _severity = v ?? _severity),
    );
  }

  Widget _perimeterDropdown() {
    return DropdownButtonFormField<String>(
      value: _perimeter,
      decoration: _dropdownDecoration(),
      icon: Icon(Icons.keyboard_arrow_down, color: primary),
      style: TextStyle(fontSize: 14, color: mainTextColor, fontFamily: 'BricolageGrotesque'),
      items: ['1 Mile', '2 Miles', '3 Miles', '5 Miles'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) => setState(() => _perimeter = v ?? _perimeter),
    );
  }

  Widget _icpField() {
    return TextField(
      controller: _icpController,
      decoration: _dropdownDecoration().copyWith(hintText: '123 Main St, City, ST 12345'),
      style: TextStyle(fontSize: 14, color: mainTextColor, fontFamily: 'BricolageGrotesque'),
    );
  }
}

// --- Edit Validation Gates ---

class EditValidationGatesModal extends StatefulWidget {
  const EditValidationGatesModal({Key? key}) : super(key: key);

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const EditValidationGatesModal(),
    );
  }

  @override
  State<EditValidationGatesModal> createState() => _EditValidationGatesModalState();
}

class _EditValidationGatesModalState extends State<EditValidationGatesModal> {
  String _containment = 'No';
  String _exception = 'No';
  String _inspection = 'Yes';
  final Set<String> _regulatory = {'CPOC'};

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < _mobileBreakpoint;
    return _modalShell(
      context: context,
      title: 'Edit Validation Gates',
      titleIcon: Icons.verified_user_outlined,
      isMobile: isMobile,
      onSave: () => Navigator.of(context).pop(),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Containment Acknowledgment'),
          const SizedBox(height: 10),
          _radioRow(['Yes', 'No'], _containment, (v) => setState(() => _containment = v)),
          const SizedBox(height: 20),
          _sectionTitle('Exception Request'),
          const SizedBox(height: 10),
          _radioRow(['Yes', 'No', 'N/A'], _exception, (v) => setState(() => _exception = v)),
          const SizedBox(height: 20),
          _sectionTitle('Independent Inspection Required'),
          const SizedBox(height: 10),
          _radioRow(['Yes', 'No'], _inspection, (v) => setState(() => _inspection = v)),
          const SizedBox(height: 20),
          _sectionTitle('Regulatory Notification'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: ['CPOC', 'PHMSA', 'NTSB', 'EPA', 'Local Fire Dept'].map((label) {
              final selected = _regulatory.contains(label);
              return InkWell(
                onTap: () => setState(() {
                  if (selected) _regulatory.remove(label); else _regulatory.add(label);
                }),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? Icons.check_box : Icons.check_box_outline_blank,
                      size: 22,
                      color: selected ? primary : lightGray,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: mainTextColor,
        fontFamily: 'BricolageGrotesque',
      ),
    );
  }

  Widget _radioRow(List<String> options, String value, ValueChanged<String> onChanged) {
    return Row(
      children: options.map((opt) {
        final selected = value == opt;
        return Padding(
          padding: const EdgeInsets.only(right: 24),
          child: InkWell(
            onTap: () => onChanged(opt),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: selected ? primary : lightGray, width: 2),
                    color: selected ? primary : Colors.transparent,
                  ),
                  child: selected ? const Center(child: Icon(Icons.circle, size: 8, color: white)) : null,
                ),
                const SizedBox(width: 8),
                Text(
                  opt,
                  style: TextStyle(
                    fontSize: 14,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// --- Edit Assigned Roles ---

class EditAssignedRolesModal extends StatefulWidget {
  const EditAssignedRolesModal({Key? key}) : super(key: key);

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => const EditAssignedRolesModal(),
    );
  }

  @override
  State<EditAssignedRolesModal> createState() => _EditAssignedRolesModalState();
}

class _EditAssignedRolesModalState extends State<EditAssignedRolesModal> {
  late Map<String, String> _roles;
  final List<String> _people = ['John Smith', 'Danny Rackow', 'Jim Turner', 'Lara Simion', 'Berry Dsouza'];

  @override
  void initState() {
    super.initState();
    _roles = {
      'Incident Commander': 'John Smith',
      'GEC Coordinator': 'Danny Rackow',
      'Field Env. Rep (FER)': 'Jim Turner',
      'Engineering Lead': 'Lara Simion',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < _mobileBreakpoint;
    final entries = _roles.entries.toList();
    return _modalShell(
      context: context,
      title: 'Edit Assigned Roles',
      titleIcon: Icons.person_outline,
      isMobile: isMobile,
      onSave: () => Navigator.of(context).pop(),
      content: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _roleDropdown(e.key, e.value),
              )).toList(),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _roleDropdown('Incident Commander', _roles['Incident Commander']!),
                      const SizedBox(height: 16),
                      _roleDropdown('GEC Coordinator', _roles['GEC Coordinator']!),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _roleDropdown('Field Env. Rep (FER)', _roles['Field Env. Rep (FER)']!),
                      const SizedBox(height: 16),
                      _roleDropdown('Engineering Lead', _roles['Engineering Lead']!),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _roleDropdown(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: _dropdownDecoration(),
          icon: Icon(Icons.keyboard_arrow_down, color: primary),
          style: TextStyle(fontSize: 14, color: mainTextColor, fontFamily: 'BricolageGrotesque'),
          items: _people.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
          onChanged: (v) => setState(() => _roles[label] = v ?? _roles[label]!),
        ),
      ],
    );
  }
}
