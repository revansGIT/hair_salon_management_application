import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/features/Home/controller/home_controller.dart';
import 'package:hairsaloon/features/admin/admin_routes.dart';
import '../../../../core/themes/themes.dart';

class HomeDrawer extends StatelessWidget {
  final HomeController controller = Get.find<HomeController>();
  HomeDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.72, // FIX #6
      child: Drawer(
        backgroundColor: Colors.white,
        child: Obx(
          () => ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildHeader(context),

              Divider(
                height: 1,
                thickness: .8,
                color: AppColors.surface, // FIX #10
              ),

              _menuItem(
                title: "Home",
                icon: Icons.home_outlined,
                onTap: () {
                  Get.back();
                  Get.toNamed('/home');
                },
              ),

              if (_isOwner)
                _menuItem(
                  title: "Admin Panel",
                  icon: Icons.admin_panel_settings_outlined,
                  onTap: () {
                    Get.back();
                    Get.toNamed(AdminRoutes.dashboard);
                  },
                ),

              if (_isEmployee)
                _menuItem(
                  title: "Employee Panel",
                  icon: Icons.work_outline,
                  onTap: () {
                    Get.back();
                    Get.toNamed('/employee/dashboard');
                  },
                ),

              Divider(
                height: 1,
                thickness: .8,
                color: AppColors.surface,
              ),

              _menuItem(
                title: "Logout",
                icon: Icons.logout,
                iconColor: AppColors.error.withValues(alpha: 0.85), // FIX #7
                textColor: AppColors.error.withValues(alpha: 0.85),
                onTap: controller.handleLogout,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // USER PROFILE HEADER (Improved)
  // ─────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    final name = controller.userDisplayName.value.trim();
    final formattedName = name.split(' ').map((e) => e.capitalize!).join(' '); // FIX #1
    final email = controller.userEmail.value.trim();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  PROFILE AVATAR UPGRADE – FIX #9
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.85),
            child: Text(
              formattedName.isNotEmpty ? formattedName[0] : "U",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 12), // FIX #8 (reduced spacing)

          // Name
          Text(
            formattedName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 4),

          // Email – FIX #3
          Text(
            email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

          // Role Badge – FIX #2
          _buildRoleChip(controller.userRole.value),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // MENU ITEM (Better alignment, no spacing issues)
  // ─────────────────────────────────────────────
  Widget _menuItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
    Color textColor = AppColors.primary,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  letterSpacing: 0, // FIX #4
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.hint),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // USER ROLE CHIP
  // ─────────────────────────────────────────────
  Widget _buildRoleChip(String role) {
    final formattedRole = role.capitalize!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20), // better blending with primary
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        formattedRole,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  bool get _isOwner =>
      controller.userRole.value.trim().toLowerCase() == "owner";

  bool get _isEmployee =>
      controller.userRole.value.trim().toLowerCase() == "employee";
}
