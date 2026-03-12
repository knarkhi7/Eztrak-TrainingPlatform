import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'scan_detail_screen.dart';

class EmployeeBarcodeScanScreen extends StatefulWidget {
  const EmployeeBarcodeScanScreen({super.key});

  @override
  State<EmployeeBarcodeScanScreen> createState() => _EmployeeBarcodeScanScreenState();
}

class _EmployeeBarcodeScanScreenState extends State<EmployeeBarcodeScanScreen> {
  bool _hasCameraPermission = false;
  bool _isRequesting = false;
  String? _lastScannedCode;
  ScanEmployeeData? _scannedEmployee;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    setState(() => _isRequesting = true);
    final status = await Permission.camera.status;

    if (status.isGranted) {
      setState(() {
        _hasCameraPermission = true;
        _isRequesting = false;
      });
      return;
    }

    if (status.isPermanentlyDenied) {
      setState(() => _isRequesting = false);
      return;
    }

    final result = await Permission.camera.request();
    setState(() {
      _hasCameraPermission = result.isGranted;
      _isRequesting = false;
    });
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
          'Employee Barcode Scan',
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
              _buildScanArea(size, isTablet),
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
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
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
              'Please scan the employee QR badge to verify their identity before starting the evaluation.',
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

  Widget _buildScanArea(Size size, bool isTablet) {
    final double scanHeight = size.height * (isTablet ? 0.55 : 0.5);

    if (_isRequesting) {
      return SizedBox(
        height: scanHeight,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF3E9B5C)),
        ),
      );
    }

    if (!_hasCameraPermission) {
      return Container(
        height: scanHeight,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt_outlined, color: white, size: 32),
              const SizedBox(height: 12),
              Text(
                'Camera permission is required\nto scan employee barcodes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 14 : 13,
                  color: white,
                  fontFamily: 'BricolageGrotesque',
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _checkPermission,
                child: const Text(
                  'Allow Camera Access',
                  style: TextStyle(
                    color: Color(0xFF71E39D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 0),
      height: scanHeight,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: MobileScanner(
                onDetect: (capture) {
                  if (_lastScannedCode != null) return;
                  final barcodes = capture.barcodes;
                  if (barcodes.isEmpty) return;
                  final raw = barcodes.first.rawValue;
                  if (raw == null) return;

                  setState(() {
                    _lastScannedCode = raw;
                    // TODO: map real barcode value to employee data from API.
                    _scannedEmployee = const ScanEmployeeData(
                      employeeId: 'JS-1985',
                      employeeName: 'John Smith',
                      companyName: 'ABC Contracting',
                    );
                  });

                  // For now, just show a small snackbar with the code.
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Scanned: $raw'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ),
          _buildCorner(Alignment.topLeft),
          _buildCorner(Alignment.topRight),
          _buildCorner(Alignment.bottomLeft),
          _buildCorner(Alignment.bottomRight),
        ],
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    const double side = 40;
    const borderWidth = 4.0;
    return Align(
      alignment: alignment,
      child: Container(
        width: side,
        height: side,
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border(
            top: alignment == Alignment.topLeft || alignment == Alignment.topRight
                ? const BorderSide(color: Color(0xFF71E39D), width: borderWidth)
                : BorderSide.none,
            left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
                ? const BorderSide(color: Color(0xFF71E39D), width: borderWidth)
                : BorderSide.none,
            right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
                ? const BorderSide(color: Color(0xFF71E39D), width: borderWidth)
                : BorderSide.none,
            bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
                ? const BorderSide(color: Color(0xFF71E39D), width: borderWidth)
                : BorderSide.none,
          ),
        ),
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
          if (_scannedEmployee == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please scan an employee badge before viewing details.'),
                duration: Duration(seconds: 2),
              ),
            );
            return;
          }

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ScanDetailScreen(data: _scannedEmployee!),
            ),
          );
        },
        child: Text(
          'View Details',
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

