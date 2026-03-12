// Example: How to add notification debugging to any screen
// Add this import to your screen file:
// import 'package:eztrak_training_platform/widgets/notification_helper.dart';

// Then add this widget to your screen's build method:
/*
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Your Screen'),
      actions: [
        // Add notification status indicator to app bar
        const NotificationStatusWidget(),
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: NotificationHelper.showNotificationSettings,
        ),
      ],
    ),
    body: Column(
      children: [
        // Add debug panel (only for development)
        if (kDebugMode) const DebugNotificationPanel(),
        
        // Your existing content
        Expanded(
          child: YourExistingContent(),
        ),
      ],
    ),
  );
}
*/

// Example: How to send a test notification from your server
/*
POST https://fcm.googleapis.com/fcm/send
Content-Type: application/json
Authorization: key=YOUR_SERVER_KEY

{
  "to": "FCM_TOKEN_FROM_DEVICE",
  "notification": {
    "title": "EZTrack Notification",
    "body": "Your request has been approved!"
  },
  "data": {
    "type": "approval",
    "requestId": "123",
    "screen": "approvals"
  }
}
*/

// Example: How to handle navigation based on notification data
/*
// In FCMService.handleNavigation method, you can add:
void handleNavigation(Map<String, dynamic> data) {
  try {
    final type = data['type'];
    final requestId = data['requestId'];
    final screen = data['screen'];
    
    switch (type) {
      case 'approval':
        Get.toNamed('/approvals');
        break;
      case 'request':
        Get.toNamed('/requests');
        break;
      case 'override':
        Get.toNamed('/override-request', arguments: {'editId': requestId});
        break;
      case 'tot':
        Get.toNamed('/tot-request', arguments: {'editId': requestId});
        break;
      case 'wrr':
        Get.toNamed('/wrr-request', arguments: {'editId': requestId});
        break;
      default:
        Get.toNamed('/main');
    }
  } catch (e) {
    print('❌ FCM Service - Failed to handle navigation: $e');
  }
}
*/
