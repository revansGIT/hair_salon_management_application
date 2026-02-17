// lib/features/admin/presentation/pages/employee/add_employee_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/admin/controller/employee_controller.dart';
import 'package:hairsaloon/features/admin/controller/organization_controller.dart';
import 'utils/employee_text_field.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage> {
  late EmployeeController employeeController;
  bool _isInitialized = false;
  String? _errorMessage;

  final _formKey = GlobalKey<FormState>();

  final usernameCtrl = TextEditingController();
  final fullNameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final percentCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    try {
      debugPrint('🔄 Initializing EmployeeController for AddEmployeePage...');
      
      employeeController = Get.find<EmployeeController>();
      
      debugPrint('✅ Controller found successfully');
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
      
    } catch (e, stack) {
      debugPrint('❌ Error initializing controller: $e');
      debugPrint('Stack trace: $stack');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize: ${e.toString()}';
        });
      }
    }
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    percentCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Map<String, String> splitFullName(String fullName) {
    final p = fullName.trim().split(" ");
    if (p.length == 1) return {"first_name": p[0], "last_name": ""};
    return {"first_name": p.first, "last_name": p.sublist(1).join(" ")};
  }

  void _addEmployee() {
    if (_formKey.currentState!.validate()) {
      final nameParts = splitFullName(fullNameCtrl.text.trim());

      employeeController.addEmployee(
        username: usernameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
        firstName: nameParts["first_name"]!,
        lastName: nameParts["last_name"]!,
        phone: phoneCtrl.text.trim(),
        percentageShare: percentCtrl.text.trim(),
        // No organizationId parameter needed - it will be auto-assigned
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text("Add New Employee"),
      ),

      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Show error if any
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _errorMessage = null;
                    _isInitialized = false;
                  });
                  _initializeController();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Show loading if not initialized
    if (!_isInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading...'),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _sectionHeader(),
            const SizedBox(height: 25),

            // User Fields
            _card(
              child: Column(
                children: [
                  AddEmployeeTextField(
                    label: "Username",
                    hint: "Enter username",
                    icon: Icons.person,
                    controller: usernameCtrl,
                    validator: _required,
                  ),
                  const SizedBox(height: 20),

                  AddEmployeeTextField(
                    label: "Full Name",
                    hint: "First + Last Name",
                    icon: Icons.badge,
                    controller: fullNameCtrl,
                    validator: _required,
                  ),
                  const SizedBox(height: 20),

                  AddEmployeeTextField(
                    label: "Email",
                    hint: "example@mail.com",
                    icon: Icons.email,
                    controller: emailCtrl,
                    inputType: TextInputType.emailAddress,
                    validator: _email,
                  ),
                  const SizedBox(height: 20),

                  AddEmployeeTextField(
                    label: "Phone",
                    hint: "01xxxxxxxxx",
                    icon: Icons.phone,
                    controller: phoneCtrl,
                    inputType: TextInputType.phone,
                    validator: _phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                  ),
                  const SizedBox(height: 20),

                  AddEmployeeTextField(
                    label: "Percentage Share (%)",
                    hint: "e.g. 10.00",
                    icon: Icons.percent,
                    controller: percentCtrl,
                    inputType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: _percentage,
                  ),
                  const SizedBox(height: 20),

                  AddEmployeeTextField(
                    label: "Password",
                    hint: "Minimum 6 characters",
                    icon: Icons.lock,
                    controller: passCtrl,
                    obscure: true,
                    validator: _password,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            _buttons(),
          ],
        ),
      ),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? "Required" : null;

  String? _email(String? v) {
    if (v == null || v.trim().isEmpty) return "Required";
    if (!GetUtils.isEmail(v.trim())) return "Invalid email";
    return null;
  }

  String? _phone(String? v) {
    if (v == null || v.trim().isEmpty) return "Required";
    if (!GetUtils.isPhoneNumber(v)) return "Invalid phone number";
    return null;
  }

  String? _password(String? v) =>
      v == null || v.length < 6 ? "Min 6 characters" : null;

  String? _percentage(String? v) {
    if (v == null || v.trim().isEmpty) return "Required";
    final n = double.tryParse(v);
    if (n == null) return "Invalid number";
    return (n < 0 || n > 100) ? "Must be 0–100" : null;
  }

  Widget _sectionHeader() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.person_add, size: 40, color: AppColors.primary),
          SizedBox(height: 8),
          Text("Employee Information",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      );

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black12.withOpacity(0.05),
            ),
          ],
        ),
        child: child,
      );

  Widget _buttons() => Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 55,
            child: Obx(() {
              final loading = employeeController.isLoading.value;
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: loading ? null : _addEmployee,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Add Employee"),
              );
            }),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
              onPressed: () => Get.back(),
              child: const Text("Cancel"),
            ),
          ),
        ],
      );
}