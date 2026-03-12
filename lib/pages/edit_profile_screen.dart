import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import '../widgets/common_app_bar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'Dan Miller');
  final TextEditingController _emailController = TextEditingController(text: 'dan.miller@pbfenergy.com');
  final TextEditingController _companyController = TextEditingController(text: 'PBF Energy');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: const CommonAppBar(showBackButton: true),
      body: SafeArea(
        child: _buildBody()
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildUserDetailsCard(),
          const SizedBox(height: 16),
          _buildAccountActionsCard(),
          const SizedBox(height: 20),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  Widget _buildUserDetailsCard() {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEditableField('Full Name:', _nameController),
            const SizedBox(height: 12),
            _buildDetailRow('Email:', 'dan.miller@pbfenergy.com'),
            const SizedBox(height: 12),
            _buildDetailRow('Company:', 'PBF Energy'),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: mainTextColor,
            fontWeight: FontWeight.w500,
            fontFamily: 'BricolageGrotesque',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: TextStyle(
            fontSize: 14,
            color: mainTextColor,
            fontWeight: FontWeight.w400,
            fontFamily: 'BricolageGrotesque',
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: const Color(0xFFE5E5EA), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            filled: true,
            fillColor: white,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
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
    );
  }

  Widget _buildAccountActionsCard() {
    return Container(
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
        children: [
          _buildActionItem('Delete Account', () {
            _showDeleteAccountDialog();
          }),
          _buildDivider(),
          _buildActionItem('Logout', () {
            _showLogoutDialog();
          }),
        ],
      ),
    );
  }

  Widget _buildActionItem(String title, VoidCallback onTap) {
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
            color: red,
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
    return Column(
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
              '2.0.32',
              style: TextStyle(
                fontSize: 14,
                color: mainTextColor,
                fontWeight: FontWeight.w400,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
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
              '2.0.40',
              style: TextStyle(
                fontSize: 14,
                color: red,
                fontWeight: FontWeight.w500,
                fontFamily: 'BricolageGrotesque',
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Handle delete account
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: red),
              ),
            ),
          ],
        );
      },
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
              onPressed: () {
                Navigator.of(context).pop();
                // Handle logout
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: red),
              ),
            ),
          ],
        );
      },
    );
  }
}
