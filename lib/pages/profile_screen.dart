import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';
import '../utils/preference_manager.dart';
import '../controllers/login_controller.dart';
import '../services/update_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  final LoginController _loginController = Get.find<LoginController>();
  final UpdateService _updateService = UpdateService.to;
  
  bool _isCheckingUpdate = false;
  bool _isUpdateAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkForUpdates();
  }
  
  Future<void> _checkForUpdates() async {
    setState(() {
      _isCheckingUpdate = true;
    });
    
    try {
      await _updateService.checkForUpdates(context, showDialog: false);
      setState(() {
        _isUpdateAvailable = _updateService.isUpdateAvailable();
        _isCheckingUpdate = false;
      });
    } catch (e) {
      print('❌ Error checking for updates in profile: $e');
      setState(() {
        _isCheckingUpdate = false;
      });
    }
  }

  Future<void> _loadUserData() async {
    final fullName = await PreferenceManager.getFullName();
    final email = await PreferenceManager.getUserEmailField();
    
    setState(() {
      _nameController.text = fullName ?? 'N/A';
      _emailController.text = email ?? 'N/A';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildUserDetailsCard(),
            const SizedBox(height: 16),
            _buildAccountActionsCard(),
            const SizedBox(height: 16),
              _buildVersionInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserDetailsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      width: double.infinity,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Display Name:', _nameController.text, _nameController),
          _buildDivider(),
          _buildDetailRow('Email:', _emailController.text, _emailController),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: mainTextColor,
                fontWeight: FontWeight.w500,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ),
          Expanded(
            child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: lightGray,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
          ),
        ],
      ),
    );
  }


  Widget _buildAccountActionsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 0),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionItem('Reset Password', () {
            Get.toNamed('/change-password');
          }, isPrimary: true),
          _buildDivider(),
          _buildActionItem('Logout', () {
            _showLogoutDialog();
          }),
        ],
      ),
    );
  }

  Widget _buildActionItem(String title, VoidCallback onTap, {bool isPrimary = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: isPrimary ? primary : red,
            fontWeight: FontWeight.w500,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: const Color(0xFFE5E5EA),
    );
  }

  Widget _buildVersionInfo() {
    final currentVersion = _updateService.getCurrentVersion();
    final latestVersion = _updateService.getLatestVersion();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                'Current Version:',
              style: TextStyle(
                fontSize: 14,
                color: mainTextColor,
                fontWeight: FontWeight.w500,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
            Text(
                currentVersion,
              style: TextStyle(
                fontSize: 14,
                color: mainTextColor,
                fontWeight: FontWeight.w400,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
              ),
          if (latestVersion != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Latest Version:',
                  style: TextStyle(
                    fontSize: 14,
                    color: mainTextColor,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
                Text(
                  latestVersion,
                  style: TextStyle(
                    fontSize: 14,
                    color: _isUpdateAvailable ? red : mainTextColor,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ],
            ),
          ],
          if (_isUpdateAvailable) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _updateService.showUpdateDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Update',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ),
            ),
          ],
          if (_isCheckingUpdate) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Checking for updates...',
                  style: TextStyle(
                    fontSize: 12,
                    color: lightTextColor,
                    fontFamily: 'BricolageGrotesque',
                  ),
                ),
              ],
            ),
          ],
            ],
          ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Perform logout using GetX controller
                await _loginController.logout();
              },
              child: const Text('Logout', style: TextStyle(color: red)),
            ),
          ],
        );
      },
    );
  }
}
