// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:eztrak_training_platform/theme/color.dart';
//
// class QRScannerScreen extends StatefulWidget {
//   final String title;
//
//   const QRScannerScreen({
//     Key? key,
//     this.title = 'Scan QR Code',
//   }) : super(key: key);
//
//   @override
//   State<QRScannerScreen> createState() => _QRScannerScreenState();
// }
//
// class _QRScannerScreenState extends State<QRScannerScreen> {
//   bool _isScanned = false;
//   late final MobileScannerController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = MobileScannerController(
//       detectionSpeed: DetectionSpeed.noDuplicates,
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void _handleDetection(BarcodeCapture capture) {
//     if (_isScanned) return;
//
//     String? value;
//     for (final barcode in capture.barcodes) {
//       final raw = barcode.rawValue;
//       if (raw != null && raw.isNotEmpty) {
//         value = raw;
//         break;
//       }
//     }
//
//     if (value == null) return;
//
//     setState(() {
//       _isScanned = true;
//     });
//
//     Get.back(result: value);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.black,
//         iconTheme: const IconThemeData(color: white),
//         title: Text(
//           widget.title,
//           style: const TextStyle(
//             color: white,
//             fontFamily: 'BricolageGrotesque',
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//       body: Stack(
//         children: [
//           MobileScanner(
//             controller: _controller,
//             onDetect: _handleDetection,
//           ),
//           Positioned.fill(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   width: 260,
//                   height: 260,
//                   decoration: BoxDecoration(
//                     border: Border.all(color: white.withOpacity(0.8), width: 2),
//                     borderRadius: BorderRadius.circular(24),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Text(
//                   'Align the QR code within the frame',
//                   style: TextStyle(
//                     color: white.withOpacity(0.9),
//                     fontSize: 16,
//                     fontFamily: 'BricolageGrotesque',
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
