// lib/features/Home/presentation/home_wrapper.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:hairsaloon/features/Home/presentation/EmployeeHomeScreen.dart'; // Employee Home
import 'package:hairsaloon/features/admin/presentation/pages/home/admin_home_screen.dart'; // Admin Home

class HomeWrapper extends StatelessWidget {
  const HomeWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthStorage>();
    final role = auth.getRole.toLowerCase();

    // Debug print to confirm routing logic
    print("🏠 HomeWrapper: Routing for role -> $role");

    if (role == 'employee') {
      return HomeScreen(); // This contains the booking logic
    } else {
      return AdminHomeScreen(); // This is the new read-only/dashboard view
    }
  }
}