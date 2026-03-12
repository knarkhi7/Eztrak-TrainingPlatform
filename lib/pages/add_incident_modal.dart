import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:eztrak_training_platform/widgets/form_components.dart';

const _steps = [
  _StepInfo('Caller / Source Information', Icons.person_outline),
  _StepInfo('Location of Incident', Icons.location_on_outlined),
  _StepInfo('Additional Locations', Icons.place_outlined),
  _StepInfo('Incident Details', Icons.list_alt),
  _StepInfo('Description', Icons.description_outlined),
  _StepInfo('Environmental / Safety Indicators', Icons.shield_outlined),
  _StepInfo('Supporting Information', Icons.info_outline),
];

const _mobileBreakpoint = 600.0;

class _StepInfo {
  final String title;
  final IconData icon;
  const _StepInfo(this.title, this.icon);
}

class AddIncidentModal extends StatefulWidget {
  const AddIncidentModal({Key? key}) : super(key: key);

  @override
  State<AddIncidentModal> createState() => _AddIncidentModalState();
}

class _AddIncidentModalState extends State<AddIncidentModal> {
  int _currentStep = 0;

  // Form controllers (UI only - not persisted)
  final _callerName = TextEditingController();
  final _callerPhone = TextEditingController();
  final _callerAddress = TextEditingController();
  final _locationAddress = TextEditingController();
  final _lat = TextEditingController(text: '0.000000');
  final _long = TextEditingController(text: '0.000000');
  final _intersection = TextEditingController();
  final _serviceAccount = TextEditingController();
  final _description = TextEditingController();
  final _notesByRep = TextEditingController();

  String? _source;
  bool _sameAsCallerAddress = false;
  final List<String> _assetTypes = [];
  String? _eventType;
  final List<Map<String, String?>> _safetyAnswers = List.generate(7, (_) => {'value': 'No'});
  int _additionalLocationCount = 0;

  @override
  void dispose() {
    _callerName.dispose();
    _callerPhone.dispose();
    _callerAddress.dispose();
    _locationAddress.dispose();
    _lat.dispose();
    _long.dispose();
    _intersection.dispose();
    _serviceAccount.dispose();
    _description.dispose();
    _notesByRep.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _back() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  bool get _isMobile {
    return MediaQuery.of(context).size.width < _mobileBreakpoint;
  }

  double get _contentHorizontalPadding => _isMobile ? 16 : 32;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < _mobileBreakpoint;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: isMobile
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Container(
        width: isMobile ? size.width : null,
        height: isMobile ? size.height : null,
        constraints: isMobile
            ? BoxConstraints(maxWidth: size.width, maxHeight: size.height)
            : const BoxConstraints(maxWidth: 900, maxHeight: 700),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(isMobile ? 0 : 12),
          boxShadow: isMobile
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: isMobile
            ? SafeArea(
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildMobileStepStrip(),
                    Expanded(
                      child: SingleChildScrollView(child: _buildRightContent()),
                    ),
                    _buildFooter(),
                  ],
                ),
              )
            : Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildLeftNav(),
                  Expanded(
                      child: SingleChildScrollView(
                          child: _buildRightContent())),
                ],
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileStepStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Step ${_currentStep + 1} of ${_steps.length}',
              style: TextStyle(
                fontSize: 13,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(_steps.length, (i) {
                final step = _steps[i];
                final isActive = _currentStep == i;
                final isPast = i < _currentStep;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Material(
                    color: isActive ? primary : (isPast ? primary.withOpacity(0.25) : Colors.transparent),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () => setState(() => _currentStep = i),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPast ? Icons.check_circle : step.icon,
                              size: 20,
                              color: isActive || isPast ? white : primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isActive || isPast ? white : mainTextColor,
                                fontFamily: 'BricolageGrotesque',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final padding = _isMobile ? 16.0 : 24.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, _isMobile ? 14 : 20, 8, _isMobile ? 10 : 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Add Incident',
              style: TextStyle(
                fontSize: _isMobile ? 20 : 22,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Semantics(
            label: 'Close',
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.close, color: mainTextColor, size: _isMobile ? 24 : 26),
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              style: IconButton.styleFrom(
                splashFactory: InkRipple.splashFactory,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftNav() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _steps.length,
        itemBuilder: (context, i) {
          final step = _steps[i];
          final isActive = _currentStep == i;
          final isPast = i < _currentStep;
          return Material(
            color: isActive ? primary : Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _currentStep = i),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      isPast ? Icons.check_circle : step.icon,
                      size: 22,
                      color: isActive ? white : (isPast ? primary.withOpacity(0.7) : primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isActive ? white : mainTextColor,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    final isLast = _currentStep == _steps.length - 1;
    final horizontalPadding = _isMobile ? 16.0 : 24.0;
    final footerPadding = EdgeInsets.fromLTRB(
      horizontalPadding,
      14,
      horizontalPadding,
      _isMobile ? 20 : 24,
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: footerPadding,
        child: _isMobile
            ? Row(
                children: [
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      onPressed: _currentStep > 0 ? _back : null,
                      child: Text(
                        'Back',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _currentStep > 0 ? primary : lightGray,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Material(
                      color: isLast ? green : primary,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: _next,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          child: Text(
                            isLast ? 'Submit' : 'Next',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _currentStep > 0 ? _back : null,
                    child: Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _currentStep > 0 ? primary : lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Material(
                    color: isLast ? green : primary,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: _next,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        child: Text(
                          isLast ? 'Submit' : 'Next',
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
    );
  }

  Widget _buildRightContent() {
    switch (_currentStep) {
      case 0:
        return _buildCallerSourceStep();
      case 1:
        return _buildLocationStep();
      case 2:
        return _buildAdditionalLocationsStep();
      case 3:
        return _buildIncidentDetailsStep();
      case 4:
        return _buildDescriptionStep();
      case 5:
        return _buildEnvironmentalStep();
      case 6:
        return _buildSupportingStep();
      default:
        return const SizedBox();
    }
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: _isMobile ? 18 : 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: _isMobile ? 17 : 18,
          fontWeight: FontWeight.bold,
          color: mainTextColor,
          fontFamily: 'BricolageGrotesque',
        ),
      ),
    );
  }

  Widget _twoColumnLayout(Widget first, Widget second) {
    if (_isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          first,
          const SizedBox(height: 16),
          second,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 16),
        Expanded(child: second),
      ],
    );
  }

  Widget _buildCallerSourceStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Caller / Source Information'),
          FormTextField(
            label: 'Caller Name',
            placeholder: "Enter caller's full name",
            controller: _callerName,
            isRequired: true,
          ),
          const SizedBox(height: 16),
          FormTextField(
            label: 'Caller Phone Number',
            placeholder: 'XXX-XXX-XXXX',
            controller: _callerPhone,
            isRequired: true,
          ),
          const SizedBox(height: 16),
          FormTextField(
            label: 'Caller Address',
            placeholder: 'Street address, City, State, ZIP',
            controller: _callerAddress,
            isRequired: true,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          FormDropdownField(
            label: 'Source',
            placeholder: 'Select Source',
            selectedValue: _source,
            isRequired: true,
            items: const ['Customer', 'Automated Sensor', 'Contractor', 'Other'],
            onChanged: (v) => setState(() => _source = v),
          ),
          const SizedBox(height: 16),
          FormDateField(
            label: 'Caller Date & Time',
            selectedDate: '20/02/2026, 02:56 AM',
            isRequired: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildLocationStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Location of Incident'),
          FormTextField(
            label: 'Address',
            placeholder: 'Enter incident address for GIS lookup',
            controller: _locationAddress,
            isRequired: true,
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _sameAsCallerAddress,
                  onChanged: (v) => setState(() => _sameAsCallerAddress = v ?? false),
                  activeColor: primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Same as Caller Address',
                style: TextStyle(
                  fontSize: 14,
                  color: mainTextColor,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _twoColumnLayout(
            FormTextField(
              label: 'Latitude',
              placeholder: '',
              controller: _lat,
              isRequired: true,
            ),
            FormTextField(
              label: 'Longitude',
              placeholder: '',
              controller: _long,
            ),
          ),
          const SizedBox(height: 16),
          _twoColumnLayout(
            FormTextField(
              label: 'Intersection / Landmark',
              placeholder: 'e.g., Main St & Oak Ave',
              controller: _intersection,
              isRequired: true,
            ),
            FormTextField(
              label: 'Service Account #',
              placeholder: 'Customer account number',
              controller: _serviceAccount,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Asset Type',
            style: TextStyle(
              fontSize: 14,
              color: mainTextColor,
              fontWeight: FontWeight.w500,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: ['Meter', 'Pipeline', 'Valve', 'Other', 'Regulator'].map((label) {
              final selected = _assetTypes.contains(label);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: selected,
                      onChanged: (v) {
                        setState(() {
                          if (v == true) {
                            _assetTypes.add(label);
                          } else {
                            _assetTypes.remove(label);
                          }
                        });
                      },
                      activeColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalLocationsStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Additional Locations'),
                    Text(
                      '$_additionalLocationCount location(s)',
                      style: TextStyle(
                        fontSize: 14,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: _sectionTitle('Additional Locations'),
                    ),
                    Text(
                      '$_additionalLocationCount location(s)',
                      style: TextStyle(
                        fontSize: 14,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E5EA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add New Location',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: mainTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 12),
                FormTextField(
                  label: 'Location Address',
                  placeholder: 'Enter location address...',
                  isRequired: true,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _twoColumnLayout(
                  FormTextField(
                    label: 'Latitude',
                    placeholder: '0',
                  ),
                  FormTextField(
                    label: 'Longitude',
                    placeholder: '0',
                  ),
                ),
                const SizedBox(height: 12),
                FormTextField(
                  label: 'Nearest Intersection',
                  placeholder: 'e.g., Main St & Oak Ave',
                ),
                const SizedBox(height: 12),
                FormTextField(
                  label: 'Service Account #',
                  placeholder: 'Customer account number',
                ),
                const SizedBox(height: 12),
                Text(
                  'Affected Assets',
                  style: TextStyle(
                    fontSize: 14,
                    color: mainTextColor,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: ['Meter', 'Pipeline', 'Valve', 'Other', 'Regulator'].map((label) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: false,
                            onChanged: (v) {},
                            activeColor: primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            color: mainTextColor,
                            fontFamily: 'BricolageGrotesque',
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Material(
                      color: primary,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () => setState(() => _additionalLocationCount++),
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Text(
                            'Add Location',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: primary,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _eventTypes = [
    'Water in the Main',
    'Equipment Failure (valve stuck, regulator fault, compressor shutdown, meter error)',
    'Fire / Explosion (smoke, flames, loud blast, heat damage)',
    'Gas Leak (odor, hissing, visible damage)',
    'Natural Disaster Impact (earthquake shift, flood damage, wildfire exposure)',
    'Over / Under pressure (gauge anomaly, alarm triggered, unstable flow)',
    'Pipeline Rupture (ground crack, escaping gas, visible break)',
    'Security Threat / Tampering (unauthorized access, lock broken, device interference)',
    'Third-Party Damage (dig-in, contractor strike, excavation hit)',
    'Other',
  ];

  Widget _buildIncidentDetailsStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Incident Details'),
          Text(
            'Type of Event*',
            style: TextStyle(
              fontSize: 14,
              color: mainTextColor,
              fontWeight: FontWeight.w500,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 12),
          ..._eventTypes.map((label) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Radio<String>(
                      value: label,
                      groupValue: _eventType,
                      onChanged: (v) => setState(() => _eventType = v),
                      activeColor: primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDescriptionStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Description'),
          FormTextField(
            label: 'Description',
            placeholder: 'Provide detailed description of the incident...',
            controller: _description,
            isRequired: true,
            maxLines: 6,
          ),
        ],
      ),
    );
  }

  static const _safetyQuestions = [
    'Is Water Present',
    'Is gas odor present?',
    'Is hissing sound present?',
    'Is visible damage/fire present?',
    'Are people injured?',
    'Evacuation Required?',
    'Emergency Response Notified?',
  ];

  Widget _buildEnvironmentalStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Environmental / Safety Indicators'),
          ...List.generate(_safetyQuestions.length, (i) {
            final q = _safetyQuestions[i];
            final current = _safetyAnswers[i]['value'] ?? 'No';
            final questionText = Text(
              q,
              style: TextStyle(
                fontSize: 14,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            );
            final radioRow = Row(
              mainAxisSize: MainAxisSize.min,
              children: ['Yes', 'No', 'N/A'].map((opt) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Radio<String>(
                          value: opt,
                          groupValue: current,
                          onChanged: (v) {
                            setState(() => _safetyAnswers[i]['value'] = v);
                          },
                          activeColor: blue,
                        ),
                      ),
                      const SizedBox(width: 6),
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
                );
              }).toList(),
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        questionText,
                        const SizedBox(height: 6),
                        radioRow,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 180,
                          child: questionText,
                        ),
                        radioRow,
                      ],
                    ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSupportingStep() {
    return Padding(
      padding: EdgeInsets.fromLTRB(_contentHorizontalPadding, _isMobile ? 8 : 0, _contentHorizontalPadding, _isMobile ? 32 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Supporting Information'),
          Text(
            'Upload Image',
            style: TextStyle(
              fontSize: 14,
              color: mainTextColor,
              fontWeight: FontWeight.w500,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
          const SizedBox(height: 8),
          _isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.attach_file, size: 18, color: primary),
                      label: Text(
                        'Choose Files',
                        style: TextStyle(
                          fontSize: 14,
                          color: primary,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: const BorderSide(color: primary),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'no files selected',
                      style: TextStyle(
                        fontSize: 14,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Remove',
                        style: TextStyle(
                          fontSize: 14,
                          color: primary,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.attach_file, size: 18, color: primary),
                      label: Text(
                        'Choose Files',
                        style: TextStyle(
                          fontSize: 14,
                          color: primary,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: const BorderSide(color: primary),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'no files selected',
                      style: TextStyle(
                        fontSize: 14,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'Remove',
                        style: TextStyle(
                          fontSize: 14,
                          color: primary,
                          fontFamily: 'BricolageGrotesque',
                        ),
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 20),
          FormTextField(
            label: 'Notes by Service Rep',
            placeholder: 'Add any additional notes, observations, or context about this incident...',
            controller: _notesByRep,
            isRequired: true,
            maxLines: 5,
          ),
        ],
      ),
    );
  }
}
