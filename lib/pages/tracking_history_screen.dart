import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:eztrak_training_platform/api/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import '../api/models/response_models.dart';
import '../api/api_service.dart';
import '../widgets/network_image_widget.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:media_scanner/media_scanner.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:flutter/material.dart';
class TrackingHistoryScreen extends StatefulWidget {
  final TrackingDevice device;

  const TrackingHistoryScreen({Key? key, required this.device})
      : super(key: key);

  @override
  State<TrackingHistoryScreen> createState() => _TrackingHistoryScreenState();
}

class _TrackingHistoryScreenState extends State<TrackingHistoryScreen> {
  final ApiService _apiService = ApiService();
  TrackingHistoryResponse? _historyData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTrackingHistory();
  }

  Future<void> _loadTrackingHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiService.getTrackingHistory(widget.device.id);

      if (response.success && response.data != null) {
        setState(() {
          _historyData = response.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.error ?? 'Failed to load tracking history';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading tracking history: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with title and close button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Tracking History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mainTextColor,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: mainTextColor),
                    onPressed: () => Get.back(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            // Vehicle identification section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_historyData?.deviceName != null &&
                      _historyData!.deviceName.isNotEmpty)
                    Text(
                      _historyData!.deviceName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    )
                  else ...[
                    Text(
                      'VIN: ${widget.device.vinSerial ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'License: ${widget.device.licensePlate ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'GPS: ${widget.device.tagMaster?.tagId ?? widget.device.tagMaster?.select2Text ?? widget.device.velavuTagId ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.device.attachedEquipment?.name ?? widget.device.deviceModel?.name ?? 'N/A',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Tracking history list
            Flexible(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: lightGray),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: TextStyle(
                  fontSize: 14,
                  color: lightGray,
                  fontFamily: 'BricolageGrotesque',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadTrackingHistory,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final historyItems = _historyData?.history ?? [];

    if (historyItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(
            'No tracking history available',
            style: TextStyle(
              fontSize: 14,
              color: lightGray,
              fontFamily: 'BricolageGrotesque',
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      shrinkWrap: true,
      itemCount: historyItems.length,
      itemBuilder: (context, index) {
        return _buildHistoryCard(historyItems[index], context);
      },
    );
  }

  Widget _buildHistoryCard(TrackingHistoryItem item, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: white,
        border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section with Date and Action badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: lightGray,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.formattedDate ?? '-',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: mainTextColor,
                        fontFamily: 'BricolageGrotesque',
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: primary.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    item.formattedType ?? item.type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primary,
                      fontFamily: 'BricolageGrotesque',
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company and Custodian row
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        label: 'Company',
                        value: item.company?.companyName ?? 'N/A',
                        icon: Icons.business,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoItem(
                        label: 'Custodian',
                        value: item.custodian ?? item.owner ?? 'N/A',
                        icon: Icons.person,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Condition and Equipment row
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        label: 'Condition',
                        value: item.condition?.name ?? 'N/A',
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoItem(
                        label: 'Return Date',
                        value: item.returnDate?.split("T")[0] ?? 'N/A',
                        icon: Icons.build,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Delivery Notes (if available)
                if (item.deliveryNotes != null && item.deliveryNotes!.isNotEmpty) ...[
                  _buildInfoItem(
                    label: 'Delivery Notes',
                    value: item.deliveryNotes!,
                    icon: Icons.note_outlined,
                  ),
                  const SizedBox(height: 16),
                ],
                // Notes section (if not empty)
                if (item.notes != null && item.notes!.isNotEmpty) ...[
                  _buildInfoItem(
                    label: 'Notes',
                    value: item.notes!,
                    icon: Icons.note_outlined,
                  ),
                  const SizedBox(height: 16),
                ],
                // Photos section (multiple photos)
                if (item.photos != null && item.photos!.isNotEmpty) ...[
                  // Text(
                  //   'Photos',
                  //   style: TextStyle(
                  //     fontSize: 11,
                  //     fontWeight: FontWeight.w500,
                  //     color: lightGray,
                  //     fontFamily: 'BricolageGrotesque',
                  //   ),
                  // ),
                  // const SizedBox(height: 8),

                  // Build all image URLs for batch download (once)
                  Divider(
                    color: const Color(0xFFE5E5EA),
                    height: 1,
                    thickness: 1,
                  ),
                  Builder(
                    builder: (context) {
                      final allImageUrls = item.photos!
                          .map((url) => _buildImageUrl(url))
                          .where((url) => url.isNotEmpty)
                          .toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (allImageUrls.isNotEmpty)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.download_outlined),
                              title: Text('Download all photos (${allImageUrls.length})'),
                              onTap: () => _downloadMultipleImages(allImageUrls),
                            ),
                          // Wrap(
                          //   spacing: 8,
                          //   runSpacing: 8,
                          //   children: item.photos!
                          //       .map(
                          //         (photoUrl) => _buildPhotoPreview(
                          //           photoUrl,
                          //           context,
                          //           multipleUrls: allImageUrls,
                          //         ),
                          //       )
                          //       .toList(),
                          // ),
                        ],
                      );
                    },
                  ),
                  // const SizedBox(height: 16),
                ],
                // Divider
                Divider(
                  color: const Color(0xFFE5E5EA),
                  height: 1,
                  thickness: 1,
                ),
                const SizedBox(height: 12),
                // Last Updated By
                if (item.lastUpdatedBy != null &&
                    item.lastUpdatedBy!.isNotEmpty)
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 14, color: lightGray),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Last Updated By: ${item.lastUpdatedBy}',
                          style: TextStyle(
                            fontSize: 11,
                            color: lightGray,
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

  Widget _buildInfoItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: lightGray),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ],
    );
  }

  /// Builds a properly formatted image URL from the photo path
  /// Handles various URL formats and ensures proper encoding
  String _buildImageUrl(String? photoPath) {
    if (photoPath == null || photoPath.isEmpty) {
      return '';
    }

    // If the path is already a full URL, validate and return it
    if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
      final uri = Uri.tryParse(photoPath);
      if (uri != null && uri.hasScheme) {
        return uri.toString();
      }
      // If invalid full URL, treat as path
    }

    // Remove leading slash if present to avoid double slashes
    String cleanPath = photoPath.startsWith('/')
        ? photoPath.substring(1)
        : photoPath;

    // Ensure base URL doesn't have trailing slash
    String base = ApiConstants.base.endsWith('/')
        ? ApiConstants.base.substring(0, ApiConstants.base.length - 1)
        : ApiConstants.base;

    // Use Uri.resolve to properly construct and encode the URL
    // This handles special characters automatically
    try {
      final baseUri = Uri.parse(base);
      final pathUri = Uri(path: cleanPath);
      final resolvedUri = baseUri.resolveUri(pathUri);
      return resolvedUri.toString();
    } catch (e) {
      // Fallback: manual construction with encoding
      // Split path into segments and encode each segment properly
      List<String> pathSegments = cleanPath.split('/');
      List<String> encodedSegments = pathSegments.map((segment) {
        // Check if segment is already encoded (contains %)
        if (segment.contains('%')) {
          // Already encoded, return as is
          return segment;
        }
        // Encode the segment
        return Uri.encodeComponent(segment);
      }).toList();

      String encodedPath = encodedSegments.join('/');
      String fullUrl = '$base/$encodedPath';

      print('⚠️ URL construction fallback: $fullUrl');
      return fullUrl;
    }
  }

  // ==================== PREVIOUS CODE - COMMENTED OUT ====================
  // Original _buildPhotoPreview method without download functionality
  // Widget _buildPhotoPreview(String photoUrl, BuildContext context) {
  //   // Build proper URL
  //   final imageUrl = _buildImageUrl(photoUrl);
  //
  //   if (imageUrl.isEmpty) {
  //     return const SizedBox.shrink();
  //   }
  //
  //   print('📷 Photo URL: $imageUrl');
  //
  //   return GestureDetector(
  //     onTap: () => _showFullImageInBrowser(imageUrl, context),
  //     child: Container(
  //       width: 100,
  //       height: 100,
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(8),
  //         border: Border.all(
  //           color: const Color(0xFFE5E5EA),
  //           width: 1,
  //         ),
  //       ),
  //       child: ClipRRect(
  //         borderRadius: BorderRadius.circular(8),
  //         child: NetworkImageWidget(
  //           imageUrl: imageUrl,
  //           fit: BoxFit.cover,
  //           width: 100,
  //           height: 100,
  //           borderRadius: BorderRadius.circular(8),
  //           errorWidget: Container(
  //             // width: 100,
  //             // height: 100,
  //             color: const Color(0xFFF5F5F5),
  //             child: Icon(Icons.open_in_browser, size: 24, color: lightGray),
  //           ),
  //           placeholder: Container(
  //             width: 100,
  //             height: 100,
  //             color: const Color(0xFFF5F5F5),
  //             child: Center(
  //               child: CircularProgressIndicator(
  //                 color: primary,
  //                 strokeWidth: 2,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  // ==================== END OF PREVIOUS CODE ====================

  // Note: We deliberately avoid requesting broad storage/media permissions.
  // Downloads are written into app or public Downloads directories where allowed.

  /// Downloads a single image from URL to device storage
  /// Returns the file path if successful, null otherwise
  ///
  Future<void> openIOSPhotos() async {
    final uri = Uri.parse('photos-redirect://');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void openAndroidDownloadsSafe() async {
    try {
      const intent = AndroidIntent(
        action: 'android.intent.action.VIEW_DOWNLOADS',
      );
      await intent.launch();
    } catch (_) {
      const fallback = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.APP_FILES',
      );
      await fallback.launch();
    }
  }


  // Future<void> downloadMultipleImages(List<String> urls) async {
  //   final dio = Dio();
  //
  //   for (int i = 0; i < urls.length; i++) {
  //     String fileName =
  //         'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
  //
  //     if (Platform.isAndroid) {
  //       final dirs = await getExternalStorageDirectories(
  //         type: StorageDirectory.downloads,
  //       );
  //       final path = '${dirs!.first.path}/$fileName';
  //
  //       await dio.download(urls[i], path);
  //       await MediaScanner.loadMedia(path: path);
  //     }
  //
  //     if (Platform.isIOS) {
  //       final tempDir = await getTemporaryDirectory();
  //       final path = '${tempDir.path}/$fileName';
  //
  //       await dio.download(urls[i], path);
  //
  //       final permission =
  //       await PhotoManager.requestPermissionExtend();
  //       if (permission.isAuth) {
  //         await PhotoManager.editor.saveImageWithPath(path);
  //       }
  //     }
  //   }
  //
  //   Get.snackbar(
  //     'Success',
  //     '${urls.length} images downloaded',
  //     mainButton: TextButton(
  //       onPressed: () {
  //         Platform.isAndroid
  //             ? openAndroidDownloadsSafe()
  //             : openIOSPhotos();
  //       },
  //       child: const Text('Open'),
  //     ),
  //   );
  // }
  // Future<void> downloadImage(String imageUrl) async {
  //   try {
  //     final dio = Dio();
  //     String fileName =
  //         'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
  //
  //     late String filePath;
  //
  //     if (Platform.isAndroid) {
  //       final dirs = await getExternalStorageDirectories(
  //         type: StorageDirectory.downloads,
  //       );
  //       final dir = dirs!.first;
  //       filePath = '${dir.path}/$fileName';
  //
  //       await dio.download(imageUrl, filePath);
  //
  //       // 🔥 Make visible in Gallery / Photos
  //       await MediaScanner.loadMedia(path: filePath);
  //
  //       Get.snackbar(
  //         'Downloaded',
  //         'Saved to Downloads',
  //         mainButton: TextButton(
  //           onPressed: openAndroidDownloadsSafe,
  //           child: const Text('Open'),
  //         ),
  //       );
  //     }
  //
  //     if (Platform.isIOS) {
  //       final tempDir = await getTemporaryDirectory();
  //       filePath = '${tempDir.path}/$fileName';
  //
  //       await dio.download(imageUrl, filePath);
  //
  //       final permission =
  //       await PhotoManager.requestPermissionExtend();
  //       if (!permission.isAuth) {
  //         throw 'Photo permission denied';
  //       }
  //
  //       await PhotoManager.editor.saveImageWithPath(filePath);
  //
  //       Get.snackbar(
  //         'Downloaded',
  //         'Saved to Photos',
  //         mainButton: TextButton(
  //           onPressed: openIOSPhotos,
  //           child: const Text('Open'),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     Get.snackbar(
  //       'Error',
  //       e.toString(),
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  // }

  Future<String?> _downloadImage(String imageUrl, String fileName) async {
    try {
      // Get download directory
      Directory? directory;
      if (Platform.isAndroid) {
        // Prefer the public Downloads directory on Android (no broad media permissions required).
        final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
        if (dirs != null && dirs.isNotEmpty) {
          directory = dirs.first;
        } else {
          // Fallback to app-specific external directory
          directory = await getExternalStorageDirectory();
        }
      } else if (Platform.isIOS) {
        // App documents (later you can copy/save into Photos library if desired).
        directory = await getApplicationDocumentsDirectory();
      } else {
        directory = await getDownloadsDirectory();
      }
      print(directory?.path);
      if (directory == null) {
        Get.snackbar(
          'Error',
          'Could not access download directory',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return null;
      }

      // Create downloads folder if it doesn't exist
      final downloadDir = Directory('${directory.path}/Downloads');
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      // Download file
      final dio = Dio();
      final filePath = '${downloadDir.path}/$fileName';
      await dio.download(imageUrl, filePath);

      Get.snackbar(
        'Success',
        'Image downloaded successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        mainButton: TextButton(
          onPressed: () => _openDownloadedFile(filePath),
          child: const Text(
            'Open',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

      return filePath;
    } catch (e) {
      print('Error downloading image: $e');
      Get.snackbar(
        'Error',
        'Failed to download image: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  /// Downloads multiple images from URLs
  /// Shows progress and returns list of downloaded file paths
  Future<List<String>> _downloadMultipleImages(List<String> imageUrls) async {
    List<String> downloadedPaths = [];
    int total = imageUrls.length;

    // Use ValueNotifier for reactive progress updates
    final progressNotifier = ValueNotifier<int>(0);

    // Show progress dialog with ValueListenableBuilder for real-time updates
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: ValueListenableBuilder<int>(
          valueListenable: progressNotifier,
          builder: (context, completed, _) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Downloading images...\n$completed / $total',
                      textAlign: TextAlign.center,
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
          },
        ),
      ),
      barrierDismissible: false,
    );

    try {
      for (int i = 0; i < imageUrls.length; i++) {
        final imageUrl = imageUrls[i];
        final fileName = 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

        try {
          // Get download directory
          Directory? directory;
          if (Platform.isAndroid) {
            // Prefer the public Downloads directory on Android (no broad media permissions required).
            final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
            if (dirs != null && dirs.isNotEmpty) {
              directory = dirs.first;
            } else {
              directory = await getExternalStorageDirectory();
            }
          } else if (Platform.isIOS) {
            directory = await getApplicationDocumentsDirectory();
          } else {
            directory = await getDownloadsDirectory();
          }
          // print(directory?.path);
          if (directory != null) {
            // Create downloads folder if it doesn't exist
            final downloadDir = Directory('${directory.path}/Downloads');
            if (!await downloadDir.exists()) {
              await downloadDir.create(recursive: true);
            }

            // Download file
            final dio = Dio();
            final filePath = '${downloadDir.path}/$fileName';
            print(filePath);
            await dio.download(imageUrl, filePath);

            downloadedPaths.add(filePath);
          }
        } catch (e) {
          print('Error downloading image ${i + 1}: $e');
        }

        // Update progress - this will trigger ValueListenableBuilder to rebuild
        progressNotifier.value = i + 1;

        // Small delay to ensure UI updates are visible
        await Future.delayed(const Duration(milliseconds: 50));
      }

      Get.back(); // Close progress dialog

      if (downloadedPaths.isNotEmpty) {
        final allDownloaded = downloadedPaths.length == total;

        Get.snackbar(
          'Success',
          allDownloaded
              ? 'All $total images downloaded'
              : 'Downloaded ${downloadedPaths.length} of $total images',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        if (allDownloaded) {
          // Offer to open the downloaded images.
          // Use an AlertDialog with scrollable content to avoid overflow.
          // final firstPath = downloadedPaths.first;
          // Get.dialog(
          //   AlertDialog(
          //     title: const Text('Open Images'),
          //     content: const SingleChildScrollView(
          //       child: Text('All images have been downloaded.'),
          //     ),
          //     actions: [
          //       TextButton(
          //         onPressed: () => Get.back(),
          //         child: const Text('Close'),
          //       ),
          //       TextButton(
          //         onPressed: () {
          //           Get.back();
          //           _openDownloadedFile(firstPath);
          //         },
          //         child: const Text('Open'),
          //       ),
          //     ],
          //   ),
          // );
        }
      } else {
        Get.snackbar(
          'Error',
          'Failed to download images',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.back(); // Close progress dialog
      Get.snackbar(
        'Error',
        'Error downloading images: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    return downloadedPaths;
  }

  /// Opens a downloaded file using the platform default viewer.
  /// On Android this will typically open from the Downloads folder.
  /// On iOS this opens in the system viewer / Files, where users can also see it in Photos if synced.
  Future<void> _openDownloadedFile(String path) async {
    try {

      if (Platform.isAndroid) {
        openAndroidDownloadsSafe();
      } else if (Platform.isIOS) {
        openIOSPhotos();
      }

      //final result = await OpenFilex.open(path);
      // if (result.type != ResultType.done) {
      //   Get.snackbar(
      //     'Error',
      //     'Could not open downloaded file',
      //     snackPosition: SnackPosition.TOP,
      //     backgroundColor: Colors.red,
      //     colorText: Colors.white,
      //   );
      // }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not open downloaded file: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Shows download options dialog for single or multiple images
  void _showDownloadOptions(BuildContext context, String imageUrl, {List<String>? multipleUrls}) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('Download This Image'),
                onTap: () {
                  Navigator.pop(context);
                  _downloadImage(imageUrl, 'image_${DateTime.now().millisecondsSinceEpoch}.jpg');
                },
              ),
              if (multipleUrls != null && multipleUrls.length > 1)
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text('Download All (${multipleUrls.length} images)'),
                  onTap: () {
                    Navigator.pop(context);
                    _downloadMultipleImages(multipleUrls);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Image preview widget with download option
  ///
  /// This widget displays a thumbnail preview of an image with the following features:
  /// - Tap to view full image in browser
  /// - Long press to show download options (single image or all images)
  /// - Download icon overlay (top right corner) - tap to download
  /// - Shows loading indicator while image loads
  /// - Shows error icon if image fails to load
  ///
  /// Parameters:
  /// - photoUrl: The photo path/URL to display
  /// - context: BuildContext for showing dialogs
  /// - multipleUrls: Optional list of all image URLs for batch download
  // ignore: unused_element
  Widget _buildPhotoPreview(String photoUrl, BuildContext context, {List<String>? multipleUrls}) {
    // Build proper URL
    final imageUrl = _buildImageUrl(photoUrl);

    if (imageUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    print('📷 Photo URL: $imageUrl');

    return GestureDetector(
      // Tap to view full image in browser
      // onTap: () => _showFullImageInBrowser(imageUrl, context),
      onTap: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
      // Long press to show download options
      onLongPress: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE5E5EA),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Image preview
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NetworkImageWidget(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: 100,
                height: 100,
                borderRadius: BorderRadius.circular(8),
                // Error widget: shows icon when image fails to load
                errorWidget: Container(
                  color: const Color(0xFFF5F5F5),
                  child: Icon(Icons.download, size: 24, color: lightGray),
                ),
                // Placeholder: shows loading indicator while image loads
                placeholder: Container(
                  width: 100,
                  height: 100,
                  color: const Color(0xFFF5F5F5),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
            ),
            // Download icon overlay (top right corner)
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.download_for_offline_outlined,
                    size: 16,
                    color: white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  void _showFullImage(String photoUrl, BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: NetworkImageWidget(
                  imageUrl: photoUrl,
                  fit: BoxFit.contain,
                  errorWidget: Container(
                    color: Colors.black87,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image_outlined,
                            size: 60,
                            color: white,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load image',
                            style: TextStyle(
                              fontSize: 14,
                              color: white,
                              fontFamily: 'BricolageGrotesque',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  placeholder: Container(
                    color: Colors.black87,
                    child: Center(
                      child: CircularProgressIndicator(color: white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: white, size: 20),
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ignore: unused_element
  // void _showFullImageInBrowser(String photoUrl, BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => _ImageBrowserDialog(photoUrl: photoUrl),
  //   );
  // }
}

// class _ImageBrowserDialog extends StatefulWidget {
//   final String photoUrl;
//
//   const _ImageBrowserDialog({required this.photoUrl});
//
//   @override
//   State<_ImageBrowserDialog> createState() => _ImageBrowserDialogState();
// }
//
// class _ImageBrowserDialogState extends State<_ImageBrowserDialog> {
//   bool _isLoading = true;
//   bool _hasError = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.all(20),
//       child: Stack(
//         children: [
//           Center(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: Container(
//                 width: double.infinity,
//                 height: double.infinity,
//                 color: Colors.black87,
//                 child: Stack(
//                   children: [
//                     InAppWebView(
//                       initialUrlRequest: URLRequest(
//                         url: WebUri(widget.photoUrl),
//                       ),
//                       initialSettings: InAppWebViewSettings(
//                         javaScriptEnabled: true,
//                         useShouldOverrideUrlLoading: true,
//                         transparentBackground: true,
//                         supportZoom: true,
//                         builtInZoomControls: true,
//                         displayZoomControls: false,
//                       ),
//                       onLoadStart: (controller, url) {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = true;
//                             _hasError = false;
//                           });
//                         }
//                       },
//                       onLoadStop: (controller, url) async {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                           });
//                         }
//                       },
//                       onReceivedError: (controller, request, error) {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                             _hasError = true;
//                           });
//                         }
//                       },
//                     ),
//                     if (_isLoading)
//                       Container(
//                         color: Colors.black87,
//                         child: Center(
//                           child: CircularProgressIndicator(
//                             color: white,
//                             strokeWidth: 2,
//                           ),
//                         ),
//                       ),
//                     if (_hasError && !_isLoading)
//                       Container(
//                         color: Colors.black87,
//                         child: Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.broken_image_outlined,
//                                 size: 60,
//                                 color: white,
//                               ),
//                               const SizedBox(height: 16),
//                               Text(
//                                 'Failed to load image',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: white,
//                                   fontFamily: 'BricolageGrotesque',
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             top: 20,
//             right: 20,
//             child: IconButton(
//               icon: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.close, color: white, size: 20),
//               ),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class TrackingHistoryScreen extends StatefulWidget {
//   final TrackingDevice device;
//
//   const TrackingHistoryScreen({Key? key, required this.device})
//     : super(key: key);
//
//   @override
//   State<TrackingHistoryScreen> createState() => _TrackingHistoryScreenState();
// }
//
// class _TrackingHistoryScreenState extends State<TrackingHistoryScreen> {
//   final ApiService _apiService = ApiService();
//   TrackingHistoryResponse? _historyData;
//   bool _isLoading = true;
//   String? _errorMessage;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadTrackingHistory();
//   }
//
//   Future<void> _loadTrackingHistory() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//
//     try {
//       final response = await _apiService.getTrackingHistory(widget.device.id);
//
//       if (response.success && response.data != null) {
//         setState(() {
//           _historyData = response.data;
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _errorMessage = response.error ?? 'Failed to load tracking history';
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error loading tracking history: $e';
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.all(20),
//       child: Container(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery.of(context).size.height * 0.9,
//         ),
//         decoration: BoxDecoration(
//           color: white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 20,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Header with title and close button
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Text(
//                     'Tracking History',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: mainTextColor,
//                       fontFamily: 'BricolageGrotesque',
//                     ),
//                   ),
//                   const Spacer(),
//                   IconButton(
//                     icon: Icon(Icons.close, color: mainTextColor),
//                     onPressed: () => Get.back(),
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                   ),
//                 ],
//               ),
//             ),
//             // Vehicle identification section
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//               decoration: BoxDecoration(
//                 border: Border(
//                   bottom: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (_historyData?.deviceName != null &&
//                       _historyData!.deviceName.isNotEmpty)
//                     Text(
//                       _historyData!.deviceName,
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     )
//                   else ...[
//                     Text(
//                       'VIN: ${widget.device.vinSerial ?? 'N/A'}',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'License: ${widget.device.licensePlate ?? 'N/A'}',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'GPS: ${widget.device.tagMaster?.tagId ?? widget.device.tagMaster?.select2Text ?? widget.device.velavuTagId ?? 'N/A'}',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       widget.device.attachedEquipment?.name ?? widget.device.deviceModel?.name ?? 'N/A',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             // Tracking history list
//             Flexible(child: _buildContent()),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildContent() {
//     if (_isLoading) {
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.all(40),
//           child: CircularProgressIndicator(),
//         ),
//       );
//     }
//
//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(40),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 48, color: lightGray),
//               const SizedBox(height: 16),
//               Text(
//                 _errorMessage!,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: lightGray,
//                   fontFamily: 'BricolageGrotesque',
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: _loadTrackingHistory,
//                 child: const Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     final historyItems = _historyData?.history ?? [];
//
//     if (historyItems.isEmpty) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(40),
//           child: Text(
//             'No tracking history available',
//             style: TextStyle(
//               fontSize: 14,
//               color: lightGray,
//               fontFamily: 'BricolageGrotesque',
//             ),
//           ),
//         ),
//       );
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.all(20),
//       shrinkWrap: true,
//       itemCount: historyItems.length,
//       itemBuilder: (context, index) {
//         return _buildHistoryCard(historyItems[index], context);
//       },
//     );
//   }
//
//   Widget _buildHistoryCard(TrackingHistoryItem item, BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: white,
//         border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header section with Date and Action badge
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF5F5F5),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Date',
//                       style: TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                         color: lightGray,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       item.formattedDate ?? '-',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     color: primary.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: primary.withOpacity(0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     item.formattedType ?? item.type,
//                     style: TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: primary,
//                       fontFamily: 'BricolageGrotesque',
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Content section
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Company and Custodian row
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildInfoItem(
//                         label: 'Company',
//                         value: item.company?.companyName ?? 'N/A',
//                         icon: Icons.business,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildInfoItem(
//                         label: 'Custodian',
//                         value: item.custodian ?? item.owner ?? 'N/A',
//                         icon: Icons.person,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Condition and Equipment row
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _buildInfoItem(
//                         label: 'Condition',
//                         value: item.condition?.name ?? 'N/A',
//                         icon: Icons.check_circle_outline,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: _buildInfoItem(
//                         label: 'Return Date',
//                         value: item.returnDate?.split("T")[0] ?? 'N/A',
//                         icon: Icons.build,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 // Delivery Notes (if available)
//                 if (item.deliveryNotes != null && item.deliveryNotes!.isNotEmpty) ...[
//                   _buildInfoItem(
//                     label: 'Delivery Notes',
//                     value: item.deliveryNotes!,
//                     icon: Icons.note_outlined,
//                   ),
//                   const SizedBox(height: 16),
//                 ],
//                 // Notes section (if not empty)
//                 if (item.notes != null && item.notes!.isNotEmpty) ...[
//                   _buildInfoItem(
//                     label: 'Notes',
//                     value: item.notes!,
//                     icon: Icons.note_outlined,
//                   ),
//                   const SizedBox(height: 16),
//                 ],
//                 // Photos section (multiple photos)
//                 if (item.photos != null && item.photos!.isNotEmpty) ...[
//                   // Text(
//                   //   'Photos',
//                   //   style: TextStyle(
//                   //     fontSize: 11,
//                   //     fontWeight: FontWeight.w500,
//                   //     color: lightGray,
//                   //     fontFamily: 'BricolageGrotesque',
//                   //   ),
//                   // ),
//                   // const SizedBox(height: 8),
//
//                   // Build all image URLs for batch download (once)
//                   Divider(
//                     color: const Color(0xFFE5E5EA),
//                     height: 1,
//                     thickness: 1,
//                   ),
//                   Builder(
//                     builder: (context) {
//                       final allImageUrls = item.photos!
//                           .map((url) => _buildImageUrl(url))
//                           .where((url) => url.isNotEmpty)
//                           .toList();
//
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           if (allImageUrls.isNotEmpty)
//                             ListTile(
//                               contentPadding: EdgeInsets.zero,
//                               leading: const Icon(Icons.download_outlined),
//                               title: Text('Download all photos (${allImageUrls.length})'),
//                               onTap: () => _downloadMultipleImages(allImageUrls),
//                             ),
//                           // Wrap(
//                           //   spacing: 8,
//                           //   runSpacing: 8,
//                           //   children: item.photos!
//                           //       .map(
//                           //         (photoUrl) => _buildPhotoPreview(
//                           //           photoUrl,
//                           //           context,
//                           //           multipleUrls: allImageUrls,
//                           //         ),
//                           //       )
//                           //       .toList(),
//                           // ),
//                         ],
//                       );
//                     },
//                   ),
//                  // const SizedBox(height: 16),
//                 ],
//                 // Divider
//                 Divider(
//                   color: const Color(0xFFE5E5EA),
//                   height: 1,
//                   thickness: 1,
//                 ),
//                 const SizedBox(height: 12),
//                 // Last Updated By
//                 if (item.lastUpdatedBy != null &&
//                     item.lastUpdatedBy!.isNotEmpty)
//                   Row(
//                     children: [
//                       Icon(Icons.person_outline, size: 14, color: lightGray),
//                       const SizedBox(width: 6),
//                       Expanded(
//                         child: Text(
//                           'Last Updated By: ${item.lastUpdatedBy}',
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: lightGray,
//                             fontFamily: 'BricolageGrotesque',
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoItem({
//     required String label,
//     required String value,
//     required IconData icon,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(icon, size: 14, color: lightGray),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 11,
//                 fontWeight: FontWeight.w500,
//                 color: lightGray,
//                 fontFamily: 'BricolageGrotesque',
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 6),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: mainTextColor,
//             fontFamily: 'BricolageGrotesque',
//           ),
//         ),
//       ],
//     );
//   }
//
//   /// Builds a properly formatted image URL from the photo path
//   /// Handles various URL formats and ensures proper encoding
//   String _buildImageUrl(String? photoPath) {
//     if (photoPath == null || photoPath.isEmpty) {
//       return '';
//     }
//
//     // If the path is already a full URL, validate and return it
//     if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
//       final uri = Uri.tryParse(photoPath);
//       if (uri != null && uri.hasScheme) {
//         return uri.toString();
//       }
//       // If invalid full URL, treat as path
//     }
//
//     // Remove leading slash if present to avoid double slashes
//     String cleanPath = photoPath.startsWith('/')
//         ? photoPath.substring(1)
//         : photoPath;
//
//     // Ensure base URL doesn't have trailing slash
//     String base = ApiConstants.base.endsWith('/')
//         ? ApiConstants.base.substring(0, ApiConstants.base.length - 1)
//         : ApiConstants.base;
//
//     // Use Uri.resolve to properly construct and encode the URL
//     // This handles special characters automatically
//     try {
//       final baseUri = Uri.parse(base);
//       final pathUri = Uri(path: cleanPath);
//       final resolvedUri = baseUri.resolveUri(pathUri);
//       return resolvedUri.toString();
//     } catch (e) {
//       // Fallback: manual construction with encoding
//       // Split path into segments and encode each segment properly
//       List<String> pathSegments = cleanPath.split('/');
//       List<String> encodedSegments = pathSegments.map((segment) {
//         // Check if segment is already encoded (contains %)
//         if (segment.contains('%')) {
//           // Already encoded, return as is
//           return segment;
//         }
//         // Encode the segment
//         return Uri.encodeComponent(segment);
//       }).toList();
//
//       String encodedPath = encodedSegments.join('/');
//       String fullUrl = '$base/$encodedPath';
//
//       print('⚠️ URL construction fallback: $fullUrl');
//       return fullUrl;
//     }
//   }
//
//   // ==================== PREVIOUS CODE - COMMENTED OUT ====================
//   // Original _buildPhotoPreview method without download functionality
//   // Widget _buildPhotoPreview(String photoUrl, BuildContext context) {
//   //   // Build proper URL
//   //   final imageUrl = _buildImageUrl(photoUrl);
//   //
//   //   if (imageUrl.isEmpty) {
//   //     return const SizedBox.shrink();
//   //   }
//   //
//   //   print('📷 Photo URL: $imageUrl');
//   //
//   //   return GestureDetector(
//   //     onTap: () => _showFullImageInBrowser(imageUrl, context),
//   //     child: Container(
//   //       width: 100,
//   //       height: 100,
//   //       decoration: BoxDecoration(
//   //         borderRadius: BorderRadius.circular(8),
//   //         border: Border.all(
//   //           color: const Color(0xFFE5E5EA),
//   //           width: 1,
//   //         ),
//   //       ),
//   //       child: ClipRRect(
//   //         borderRadius: BorderRadius.circular(8),
//   //         child: NetworkImageWidget(
//   //           imageUrl: imageUrl,
//   //           fit: BoxFit.cover,
//   //           width: 100,
//   //           height: 100,
//   //           borderRadius: BorderRadius.circular(8),
//   //           errorWidget: Container(
//   //             // width: 100,
//   //             // height: 100,
//   //             color: const Color(0xFFF5F5F5),
//   //             child: Icon(Icons.open_in_browser, size: 24, color: lightGray),
//   //           ),
//   //           placeholder: Container(
//   //             width: 100,
//   //             height: 100,
//   //             color: const Color(0xFFF5F5F5),
//   //             child: Center(
//   //               child: CircularProgressIndicator(
//   //                 color: primary,
//   //                 strokeWidth: 2,
//   //               ),
//   //             ),
//   //           ),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }
//   // ==================== END OF PREVIOUS CODE ====================
//
//   // Note: We deliberately avoid requesting broad storage/media permissions.
//   // Downloads are written into app or public Downloads directories where allowed.
//
//   /// Downloads a single image from URL to device storage
//   /// Returns the file path if successful, null otherwise
//   Future<String?> _downloadImage(String imageUrl, String fileName) async {
//     try {
//       // Get download directory
//       Directory? directory;
//       if (Platform.isAndroid) {
//         // Prefer the public Downloads directory on Android (no broad media permissions required).
//         final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
//         if (dirs != null && dirs.isNotEmpty) {
//           directory = dirs.first;
//         } else {
//           // Fallback to app-specific external directory
//           directory = await getExternalStorageDirectory();
//         }
//       } else if (Platform.isIOS) {
//         // App documents (later you can copy/save into Photos library if desired).
//         directory = await getApplicationDocumentsDirectory();
//       } else {
//         directory = await getDownloadsDirectory();
//       }
// print(directory?.path);
//       if (directory == null) {
//         Get.snackbar(
//           'Error',
//           'Could not access download directory',
//           snackPosition: SnackPosition.TOP,
//           backgroundColor: Colors.red,
//           colorText: Colors.white,
//         );
//         return null;
//       }
//
//       // Create downloads folder if it doesn't exist
//       final downloadDir = Directory('${directory.path}/Downloads');
//       if (!await downloadDir.exists()) {
//         await downloadDir.create(recursive: true);
//       }
//
//       // Download file
//       final dio = Dio();
//       final filePath = '${downloadDir.path}/$fileName';
//       await dio.download(imageUrl, filePath);
//
//       Get.snackbar(
//         'Success',
//         'Image downloaded successfully',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//         duration: const Duration(seconds: 3),
//         mainButton: TextButton(
//           onPressed: () => _openDownloadedFile(filePath),
//           child: const Text(
//             'Open',
//             style: TextStyle(color: Colors.white),
//           ),
//         ),
//       );
//
//       return filePath;
//     } catch (e) {
//       print('Error downloading image: $e');
//       Get.snackbar(
//         'Error',
//         'Failed to download image: $e',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//       return null;
//     }
//   }
//
//   /// Downloads multiple images from URLs
//   /// Shows progress and returns list of downloaded file paths
//   Future<List<String>> _downloadMultipleImages(List<String> imageUrls) async {
//     List<String> downloadedPaths = [];
//     int total = imageUrls.length;
//
//     // Use ValueNotifier for reactive progress updates
//     final progressNotifier = ValueNotifier<int>(0);
//
//     // Show progress dialog with ValueListenableBuilder for real-time updates
//     Get.dialog(
//       WillPopScope(
//         onWillPop: () async => false,
//         child: ValueListenableBuilder<int>(
//           valueListenable: progressNotifier,
//           builder: (context, completed, _) {
//             return Dialog(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const CircularProgressIndicator(),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Downloading images...\n$completed / $total',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: mainTextColor,
//                         fontFamily: 'BricolageGrotesque',
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//       barrierDismissible: false,
//     );
//
//     try {
//       for (int i = 0; i < imageUrls.length; i++) {
//         final imageUrl = imageUrls[i];
//         final fileName = 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
//
//         try {
//           // Get download directory
//           Directory? directory;
//           if (Platform.isAndroid) {
//             // Prefer the public Downloads directory on Android (no broad media permissions required).
//             final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
//             if (dirs != null && dirs.isNotEmpty) {
//               directory = dirs.first;
//             } else {
//               directory = await getExternalStorageDirectory();
//             }
//           } else if (Platform.isIOS) {
//             directory = await getApplicationDocumentsDirectory();
//           } else {
//             directory = await getDownloadsDirectory();
//           }
//        // print(directory?.path);
//           if (directory != null) {
//             // Create downloads folder if it doesn't exist
//             final downloadDir = Directory('${directory.path}/Downloads');
//             if (!await downloadDir.exists()) {
//               await downloadDir.create(recursive: true);
//             }
//
//             // Download file
//             final dio = Dio();
//             final filePath = '${downloadDir.path}/$fileName';
//             print(filePath);
//             await dio.download(imageUrl, filePath);
//
//             downloadedPaths.add(filePath);
//           }
//         } catch (e) {
//           print('Error downloading image ${i + 1}: $e');
//         }
//
//         // Update progress - this will trigger ValueListenableBuilder to rebuild
//         progressNotifier.value = i + 1;
//
//         // Small delay to ensure UI updates are visible
//         await Future.delayed(const Duration(milliseconds: 50));
//       }
//
//       Get.back(); // Close progress dialog
//
//       if (downloadedPaths.isNotEmpty) {
//         final allDownloaded = downloadedPaths.length == total;
//
//         Get.snackbar(
//           'Success',
//           allDownloaded
//               ? 'All $total images downloaded'
//               : 'Downloaded ${downloadedPaths.length} of $total images',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//           duration: const Duration(seconds: 3),
//         );
//
//         if (allDownloaded) {
//           // Offer to open the downloaded images.
//           // Use an AlertDialog with scrollable content to avoid overflow.
//           final firstPath = downloadedPaths.first;
//           Get.dialog(
//             AlertDialog(
//               title: const Text('Open Images'),
//               content: const SingleChildScrollView(
//                 child: Text('All images have been downloaded.'),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Get.back(),
//                   child: const Text('Close'),
//                 ),
//                 TextButton(
//                   onPressed: () {
//                     Get.back();
//                     _openDownloadedFile(firstPath);
//                   },
//                   child: const Text('Open'),
//                 ),
//               ],
//             ),
//           );
//         }
//       } else {
//         Get.snackbar(
//           'Error',
//           'Failed to download images',
//           snackPosition: SnackPosition.TOP,
//           backgroundColor: Colors.red,
//           colorText: Colors.white,
//         );
//       }
//     } catch (e) {
//       Get.back(); // Close progress dialog
//       Get.snackbar(
//         'Error',
//         'Error downloading images: $e',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//
//     return downloadedPaths;
//   }
//
//   /// Opens a downloaded file using the platform default viewer.
//   /// On Android this will typically open from the Downloads folder.
//   /// On iOS this opens in the system viewer / Files, where users can also see it in Photos if synced.
//   Future<void> _openDownloadedFile(String path) async {
//     try {
//
//       if (Platform.isAndroid) {
//         openAndroidDownloads();
//       } else if (Platform.isIOS) {
//         openIOSPhotos();
//       }
//
//       //final result = await OpenFilex.open(path);
//       if (result.type != ResultType.done) {
//         Get.snackbar(
//           'Error',
//           'Could not open downloaded file',
//           snackPosition: SnackPosition.TOP,
//           backgroundColor: Colors.red,
//           colorText: Colors.white,
//         );
//       }
//     } catch (e) {
//       Get.snackbar(
//         'Error',
//         'Could not open downloaded file: $e',
//         snackPosition: SnackPosition.TOP,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
//
//   /// Shows download options dialog for single or multiple images
//   void _showDownloadOptions(BuildContext context, String imageUrl, {List<String>? multipleUrls}) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => SafeArea(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               ListTile(
//                 leading: const Icon(Icons.download),
//                 title: const Text('Download This Image'),
//                 onTap: () {
//                   Navigator.pop(context);
//                   _downloadImage(imageUrl, 'image_${DateTime.now().millisecondsSinceEpoch}.jpg');
//                 },
//               ),
//               if (multipleUrls != null && multipleUrls.length > 1)
//                 ListTile(
//                   leading: const Icon(Icons.download_outlined),
//                   title: Text('Download All (${multipleUrls.length} images)'),
//                   onTap: () {
//                     Navigator.pop(context);
//                     _downloadMultipleImages(multipleUrls);
//                   },
//                 ),
//               ListTile(
//                 leading: const Icon(Icons.cancel),
//                 title: const Text('Cancel'),
//                 onTap: () => Navigator.pop(context),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Image preview widget with download option
//   ///
//   /// This widget displays a thumbnail preview of an image with the following features:
//   /// - Tap to view full image in browser
//   /// - Long press to show download options (single image or all images)
//   /// - Download icon overlay (top right corner) - tap to download
//   /// - Shows loading indicator while image loads
//   /// - Shows error icon if image fails to load
//   ///
//   /// Parameters:
//   /// - photoUrl: The photo path/URL to display
//   /// - context: BuildContext for showing dialogs
//   /// - multipleUrls: Optional list of all image URLs for batch download
//   // ignore: unused_element
//   Widget _buildPhotoPreview(String photoUrl, BuildContext context, {List<String>? multipleUrls}) {
//     // Build proper URL
//     final imageUrl = _buildImageUrl(photoUrl);
//
//     if (imageUrl.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     print('📷 Photo URL: $imageUrl');
//
//     return GestureDetector(
//       // Tap to view full image in browser
//       // onTap: () => _showFullImageInBrowser(imageUrl, context),
//       onTap: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
//       // Long press to show download options
//       onLongPress: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
//       child: Container(
//         width: 100,
//         height: 100,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: const Color(0xFFE5E5EA),
//             width: 1,
//           ),
//         ),
//         child: Stack(
//           children: [
//             // Image preview
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: NetworkImageWidget(
//                 imageUrl: imageUrl,
//                 fit: BoxFit.cover,
//                 width: 100,
//                 height: 100,
//                 borderRadius: BorderRadius.circular(8),
//                 // Error widget: shows icon when image fails to load
//                 errorWidget: Container(
//                   color: const Color(0xFFF5F5F5),
//                   child: Icon(Icons.download, size: 24, color: lightGray),
//                 ),
//                 // Placeholder: shows loading indicator while image loads
//                 placeholder: Container(
//                   width: 100,
//                   height: 100,
//                   color: const Color(0xFFF5F5F5),
//                   child: Center(
//                     child: CircularProgressIndicator(
//                       color: primary,
//                       strokeWidth: 2,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             // Download icon overlay (top right corner)
//             Positioned(
//               top: 4,
//               right: 4,
//               child: GestureDetector(
//                 onTap: () => _showDownloadOptions(context, imageUrl, multipleUrls: multipleUrls),
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.black54,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: Icon(
//                     Icons.download_for_offline_outlined,
//                     size: 16,
//                     color: white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ignore: unused_element
//   void _showFullImage(String photoUrl, BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.all(20),
//         child: Stack(
//           children: [
//             Center(
//               child: InteractiveViewer(
//                 child: NetworkImageWidget(
//                   imageUrl: photoUrl,
//                   fit: BoxFit.contain,
//                   errorWidget: Container(
//                     color: Colors.black87,
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             Icons.broken_image_outlined,
//                             size: 60,
//                             color: white,
//                           ),
//                           const SizedBox(height: 16),
//                           Text(
//                             'Failed to load image',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: white,
//                               fontFamily: 'BricolageGrotesque',
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   placeholder: Container(
//                     color: Colors.black87,
//                     child: Center(
//                       child: CircularProgressIndicator(color: white),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 20,
//               right: 20,
//               child: IconButton(
//                 icon: Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.black54,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.close, color: white, size: 20),
//                 ),
//                 onPressed: () => Navigator.of(context).pop(),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   // ignore: unused_element
//   void _showFullImageInBrowser(String photoUrl, BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => _ImageBrowserDialog(photoUrl: photoUrl),
//     );
//   }
// }
//
// class _ImageBrowserDialog extends StatefulWidget {
//   final String photoUrl;
//
//   const _ImageBrowserDialog({required this.photoUrl});
//
//   @override
//   State<_ImageBrowserDialog> createState() => _ImageBrowserDialogState();
// }
//
// class _ImageBrowserDialogState extends State<_ImageBrowserDialog> {
//   bool _isLoading = true;
//   bool _hasError = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.all(20),
//       child: Stack(
//         children: [
//           Center(
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: Container(
//                 width: double.infinity,
//                 height: double.infinity,
//                 color: Colors.black87,
//                 child: Stack(
//                   children: [
//                     InAppWebView(
//                       initialUrlRequest: URLRequest(
//                         url: WebUri(widget.photoUrl),
//                       ),
//                       initialSettings: InAppWebViewSettings(
//                         javaScriptEnabled: true,
//                         useShouldOverrideUrlLoading: true,
//                         transparentBackground: true,
//                         supportZoom: true,
//                         builtInZoomControls: true,
//                         displayZoomControls: false,
//                       ),
//                       onLoadStart: (controller, url) {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = true;
//                             _hasError = false;
//                           });
//                         }
//                       },
//                       onLoadStop: (controller, url) async {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                           });
//                         }
//                       },
//                       onReceivedError: (controller, request, error) {
//                         if (mounted) {
//                           setState(() {
//                             _isLoading = false;
//                             _hasError = true;
//                           });
//                         }
//                       },
//                     ),
//                     if (_isLoading)
//                       Container(
//                         color: Colors.black87,
//                         child: Center(
//                           child: CircularProgressIndicator(
//                             color: white,
//                             strokeWidth: 2,
//                           ),
//                         ),
//                       ),
//                     if (_hasError && !_isLoading)
//                       Container(
//                         color: Colors.black87,
//                         child: Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(
//                                 Icons.broken_image_outlined,
//                                 size: 60,
//                                 color: white,
//                               ),
//                               const SizedBox(height: 16),
//                               Text(
//                                 'Failed to load image',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: white,
//                                   fontFamily: 'BricolageGrotesque',
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             top: 20,
//             right: 20,
//             child: IconButton(
//               icon: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.close, color: white, size: 20),
//               ),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
