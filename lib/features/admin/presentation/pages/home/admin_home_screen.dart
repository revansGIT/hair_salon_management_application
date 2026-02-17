// lib/features/admin/presentation/pages/home/admin_home_screen.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/Home/widgets/slider_menu.dart';
import 'package:hairsaloon/features/admin/controller/service_controller.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel_slider;

class AdminHomeScreen extends StatelessWidget {
  AdminHomeScreen({super.key});

  final serviceController = Get.find<ServiceController>();

  @override
  Widget build(BuildContext context) {
    // Fetch data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      serviceController.fetchServices();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin ',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.primary),
        // REMOVED the actions list entirely to clear the logout icon
      ),
      drawer: HomeDrawer(), 
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAdminBanner(),
            const SizedBox(height: 24),

            // 2. Admin Quick Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Quick Actions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 12),
            _buildQuickActionsGrid(),
            
            const SizedBox(height: 24),

            // 3. Service Showcase Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(height: 24, width: 4, color: AppColors.primary),
                  const SizedBox(width: 12),
                  const Text('Service Catalogue', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Obx(() => Text('${serviceController.services.length} Services', style: TextStyle(color: AppColors.primary))),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Read-Only Service List
            Obx(() {
              if (serviceController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (serviceController.services.isEmpty) {
                return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No services found.")));
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: serviceController.services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final s = serviceController.services[i];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Icon(Icons.cut, color: AppColors.primary),
                      ),
                      title: Text(s.name ?? 'Unnamed', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(s.description ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Text("\$${s.price}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                      // No onTap action -> Read Only
                    ),
                  );
                },
              );
            }),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20, bottom: -20,
            child: Icon(Icons.admin_panel_settings, size: 150, color: Colors.white.withOpacity(0.2)),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Admin Control", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("Manage your salon, employees,\nand finances from here.", style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid() {
    final actions = [
      {'icon': Icons.people, 'label': 'Employees', 'route': '/admin/employees'},
      {'icon': Icons.business, 'label': 'Org.', 'route': '/admin/organization'},
      {'icon': Icons.attach_money, 'label': 'Finance', 'route': '/admin/transactions'},
      {'icon': Icons.subscriptions, 'label': 'Subs.', 'route': '/admin/subscription'},
    ];

    return Container(
      height: 100, // Fixed height for horizontal list
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, i) {
          return InkWell(
            onTap: () => Get.toNamed(actions[i]['route'] as String),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                  ),
                  child: Icon(actions[i]['icon'] as IconData, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                Text(actions[i]['label'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          );
        },
      ),
    );
  }
}