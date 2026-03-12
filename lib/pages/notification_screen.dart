import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';
import '../api/api_service.dart';
import '../api/models/response_models.dart';
import '../controllers/login_controller.dart';
import 'package:get/get.dart';


class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _apiService = ApiService();
  List<NotificationItem> _notifications = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  
  // Pagination
  int _currentPage = 1;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user scrolls to within 200 pixels of the bottom
      if (_hasMore && !_isLoadingMore && !_isLoading) {
        _loadMoreNotifications();
      }
    }
  }

  Future<void> _loadMoreNotifications() async {
    if (_isLoadingMore || !_hasMore) return;
    
    setState(() {
      _isLoadingMore = true;
    });
    
    _currentPage++;
    
    try {
      print('🔄 Loading more notifications (Page: $_currentPage)...');
      final response = await _apiService.getPushNotifications(page: _currentPage, perPage: 10);

      if (response.success && response.data != null) {
        print('✅ More notifications loaded successfully!');
        print('📊 New notifications: ${response.data!.length}');
        
        // Append to existing list
        setState(() {
          _notifications.addAll(response.data!);
        });
        
        // Check if there's more data
        final meta = response.meta;
        if (meta != null) {
          _hasMore = _currentPage < (meta.pageCount ?? 1);
          print('📊 Page Info: ${meta.currentPage}/${meta.pageCount}, Has More: $_hasMore');
        }
      } else {
        print('❌ Failed to load more notifications: ${response.error}');
        _currentPage--; // Rollback page increment
      }
    } catch (e) {
      print('💥 Error loading more notifications: $e');
      _currentPage--; // Rollback page increment
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadNotifications() async {
    try {
      print('🔄 Loading push notifications (Page: $_currentPage)...');
      final response = await _apiService.getPushNotifications(page: _currentPage, perPage: 10);

      if (response.success && response.data != null) {
        print('✅ Notifications loaded successfully!');
        print('📊 Total notifications: ${response.data!.length}');
        
        // Print each notification
        for (int i = 0; i < response.data!.length; i++) {
          final notification = response.data![i];
          print('📱 Notification ${i + 1}:');
          print('   ID: ${notification.id}');
          print('   Title: ${notification.displayTitle}');
          print('   Message: ${notification.displayMessage}');
          print('   Entity Type: ${notification.entityType}');
          print('   Event Type: ${notification.eventType}');
          print('   Created: ${notification.formattedCreatedOn}');
          print('   Read: ${notification.isRead}');
          print('   ---');
        }

        setState(() {
          _notifications = response.data!;
          _isLoading = false;
          _errorMessage = null;
        });
        
        // Store pagination info if available
        final meta = response.meta;
        if (meta != null) {
          _hasMore = _currentPage < (meta.pageCount ?? 1);
          print('📊 Page Info: ${meta.currentPage}/${meta.pageCount}, Has More: $_hasMore');
        }
      } else {
        print('❌ Failed to load notifications: ${response.error}');
        
        // Check if it's an authentication error (401)
        if (response.statusCode == 401) {
          print('🔐 Authentication expired, redirecting to login...');
          _handleAuthenticationError();
          return;
        }
        
        setState(() {
          _isLoading = false;
          _errorMessage = response.error ?? 'Failed to load notifications';
        });
      }
    } catch (e) {
      print('💥 Get notifications error: $e');
      
      // Check if it's a 401 error in the exception
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        print('🔐 Authentication expired, redirecting to login...');
        _handleAuthenticationError();
        return;
      }
      
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading notifications: $e';
      });
    }
  }

  void _handleAuthenticationError() {
    // Show authentication error dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Session Expired'),
          content: const Text('Your session has expired. Please login again to continue.'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                // Get LoginController and logout
                final loginController = Get.find<LoginController>();
                await loginController.logout();
              },
              child: const Text('Login Again'),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primary),
            SizedBox(height: 16),
            Text(
              'Loading Notifications...',
              style: TextStyle(
                fontSize: 16,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadNotifications,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: white,
              ),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: lightGray,
            ),
            SizedBox(height: 16),
            Text(
              'No Notifications Found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: mainTextColor,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You\'ll see notifications here when they arrive',
              style: TextStyle(
                fontSize: 14,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        _currentPage = 1;
        _hasMore = true;
        await _loadNotifications();
      },
      color: primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _notifications.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(color: primary),
              ),
            );
          }
          final notification = _notifications[index];
          return _buildNotificationCard(notification, index);
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: notification.isRead ? lightGray : primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.notifications,
            color: white,
            size: 20,
          ),
        ),
        title: Text(
          notification.displayTitle ?? 'No Title',
          style: TextStyle(
            fontSize: 16,
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.bold,
            color: mainTextColor,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification.displayMessage ?? 'No Message',
              style: TextStyle(
                fontSize: 14,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              notification.formattedCreatedOn ?? 'Unknown Date',
              style: TextStyle(
                fontSize: 12,
                color: lightGray,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: () {
          _navigateToSubmissionDetail(notification);
        },
      ),
    );
  }

  void _navigateToSubmissionDetail(NotificationItem notification) {
    if (notification.entityId == null) {
      Get.snackbar(
        'Error',
        'No entity ID available for this notification',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Map the entityType to submission type
    String submissionType;
    switch (notification.entityType?.toLowerCase()) {
      case 'totlog':
        submissionType = 'TOT';
        break;case 'TOTLog':
        submissionType = 'TOT';
        break;
      case 'overridelog':
        submissionType = 'Override';
        break;
      case 'wrrlog':
        submissionType = 'WRR';
        break;  case 'WRRLog':
        submissionType = 'WRR';
        break;
      default:
        submissionType = 'Override'; // Default fallback
    }


  }
}
