// lib/features/Home/presentation/homeScreen.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/Home/widgets/slider_menu.dart';
import 'package:hairsaloon/features/admin/model/service_model.dart';
import 'package:hairsaloon/features/admin/services/admin_api_service.dart';
import 'package:hairsaloon/features/employee/controller/employee_booking_controller.dart';
import 'package:hairsaloon/features/employee/controller/employee_service_controller.dart';
import 'package:hairsaloon/features/employee/employee_routes.dart';
import 'package:hairsaloon/features/employee/model/employee_service_model.dart';
import 'package:hairsaloon/features/auth/storage/auth_storage.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel_slider;

class HomeScreen extends StatelessWidget {
  // Use Get.find() for required controllers
  final auth = Get.find<AuthStorage>();
  
  // Remove Admin controllers
  // REMOVED: final serviceController = Get.find<ServiceController>();
  // REMOVED: final bookingController = Get.find<BookingController>();
  
  // Add Employee controllers
  final employeeServiceController = Get.find<EmployeeServiceController>();

  HomeScreen({super.key}) {
    // Ensure employee service controller is initialized
    if (!Get.isRegistered<EmployeeServiceController>()) {
      Get.put(EmployeeServiceController());
    }
  }

  // In your HomeController or employee dashboard
  void checkAndFixEmployeeId() async {
    final auth = Get.find<AuthStorage>();
    
    if (auth.isEmployee && auth.employeeId == null) {
      print('DEBUG: Employee logged in but no employee ID found');
      
      // Try to fetch employee ID
      try {
        final api = Get.find<AdminApiService>();
        final res = await api.get('/employee/employees/?user=${auth.userId}');
        
        if (res.statusCode == 200) {
          final List data = jsonDecode(res.body);
          if (data.isNotEmpty) {
            final empId = data.first['id'];
            await auth.saveEmployeeId(empId);
            print('DEBUG: Fixed Employee ID: $empId');
          }
        }
      } catch (e) {
        print('DEBUG: Could not auto-fix employee ID: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fetch employee services immediately after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      employeeServiceController.fetchEmployeeServices();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'MY SERVICES',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        iconTheme: IconThemeData(color: AppColors.primary, size: 28),
        centerTitle: false,
        // REMOVED actions: [] block that contained the notification bell
      ),
      drawer: HomeDrawer(),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==============================================
            // 1. ENHANCED IMAGE SLIDER WITH INDICATORS
            // ==============================================
            _buildEnhancedImageSlider(),
            SizedBox(height: 24),

            // ==============================================
            // 2. WELCOME SECTION
            // ==============================================
            _buildWelcomeSection(),
            SizedBox(height: 8),

            // ==============================================
            // 3. SERVICES LIST TITLE WITH DECORATION
            // ==============================================
            _buildServicesHeader(),
            SizedBox(height: 16),

            // ==============================================
            // 4. EMPLOYEE SERVICES LIST
            // ==============================================
            _buildEmployeeServicesList(),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 🎯 ENHANCED: Beautiful Image Slider with Indicators
  Widget _buildEnhancedImageSlider() {
    final List<String> imgList = [
      'assets/images/slider1.jpg', 
      'assets/images/slider2.jpg',
      'assets/images/slider3.jpg',
    ];

    final carousel_slider.CarouselSliderController _carouselController = 
      carousel_slider.CarouselSliderController();
    
    final RxInt _currentIndex = 0.obs;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Main Carousel
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  carousel_slider.CarouselSlider(
                    carouselController: _carouselController,
                    options: carousel_slider.CarouselOptions(
                      height: 200.0,
                      autoPlay: true,
                      autoPlayInterval: Duration(seconds: 5),
                      autoPlayAnimationDuration: Duration(milliseconds: 800),
                      autoPlayCurve: Curves.fastOutSlowIn,
                      viewportFraction: 1.0,
                      aspectRatio: 16/9,
                      onPageChanged: (index, reason) {
                        _currentIndex.value = index;
                      },
                    ),
                    items: imgList.map((item) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary.withValues(alpha: 0.7),
                                  AppColors.secondary.withValues(alpha: 0.7),
                                ],
                              ),
                            ),
                            child: Image.asset(
                              item,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: AppColors.secondary.withValues(alpha: 0.3),
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.photo, size: 50, color: Colors.white54),
                                    SizedBox(height: 8),
                                    Text(
                                      'My Salon Services',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  
                  // Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  
                  // Text Overlay
                  Positioned(
                    left: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Services',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                blurRadius: 10,
                                color: Colors.black.withValues(alpha: 0.5),
                              )
                            ],
                          ),
                        ),
                        Text(
                          'Manage and view your services',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            shadows: [
                              Shadow(
                                blurRadius: 5,
                                color: Colors.black.withValues(alpha: 0.5),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          
          // Custom Indicators
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: imgList.asMap().entries.map((entry) {
              return GestureDetector(
                onTap: () => _carouselController.animateToPage(entry.key),
                child: Container(
                  width: 8.0,
                  height: 8.0,
                  margin: EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentIndex.value == entry.key
                        ? AppColors.primary
                        : Colors.grey.withValues(alpha: 0.4),
                  ),
                ),
              );
            }).toList(),
          )),
        ],
      ),
    );
  }

  // 🎯 Welcome Section
  Widget _buildWelcomeSection() {
    // FIXED: Use 'auth.user' instead of 'auth.getUser'
    final userName = auth.user?.name ?? "Employee"; // Assuming SigninModel has a 'name' field
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $userName!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Manage your services and track your bookings',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // 🎯 Services Header
  Widget _buildServicesHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            height: 24,
            width: 4,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: 12),
          Text(
            'My Services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Spacer(),
          // Show count of employee services
          Obx(() => Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${employeeServiceController.myServices.length} Services',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          )),
        ],
      ),
    );
  }

  // Employee Services List - Only this remains
  Widget _buildEmployeeServicesList() {
    return Obx(() {
      if (employeeServiceController.isLoading.value) {
        return _buildLoadingState();
      }

      final items = employeeServiceController.myServices;

      if (items.isEmpty) {
        return _buildEmptyState(
          title: "No Services Added",
          subtitle: "You haven't added any services yet",
          buttonText: "Add My First Service",
          onPressed: () => Get.toNamed('/employee/services'),
        );
      }

      return _buildServiceListView(
        itemCount: items.length,
        itemBuilder: (_, i) {
          final EmployeeServiceModel s = items[i];
          return _buildServiceListItem(
            title: s.serviceName ?? 'Unnamed Service',
            subtitle: s.serviceDescription ?? 'No description available',
            price: s.servicePrice,
            onTap: () {
              // Navigate to booking page with the service as argument
              Get.toNamed(
                EmployeeRoutes.booking,
                arguments: s, // Pass directly, not in a Map
              );
            },
          );
        },
      );
    });
  }

  // 🎯 Service List View
  Widget _buildServiceListView({
    required int itemCount,
    required NullableIndexedWidgetBuilder itemBuilder,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: ListView.separated(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => SizedBox(height: 12),
        itemBuilder: itemBuilder,
      ),
    );
  }

  // 🎯 Beautiful Service List Item
  Widget _buildServiceListItem({
    required String title,
    required String subtitle,
    required String? price,
    required VoidCallback onTap,
  }) {
    final double? parsedPrice = double.tryParse(price ?? '0');
    final String displayPrice = parsedPrice == null || parsedPrice == 0
        ? 'FREE' 
        : '${parsedPrice.toStringAsFixed(2)} BDT';

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              // Service Icon with Gradient
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.face_retouching_natural, color: Colors.white, size: 24),
              ),
              SizedBox(width: 16),
              
              // Service Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              
              // Price with beautiful styling
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
                ),
                child: Text(
                  displayPrice,
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🎯 Loading State
  Widget _buildLoadingState() {
    return Container(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
            SizedBox(height: 16),
            Text(
              'Loading Your Services...',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🎯 Empty State
  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(Icons.style_outlined, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black45,
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}