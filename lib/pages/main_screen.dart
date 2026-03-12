import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eztrak_training_platform/theme/color.dart';
import 'package:eztrak_training_platform/controllers/login_controller.dart';
import 'home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure LoginController is available
    Get.put(LoginController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      body: const HomeScreen(),
    );
  }
}
