import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hairsaloon/core/themes/themes.dart';
import 'package:hairsaloon/features/auth/signup/controller/signup_controller.dart';
import 'package:hairsaloon/features/auth/signup/presentation/utils/sign_up_textfield.dart';
import 'package:hairsaloon/routes/routes.dart';

class Signup extends StatelessWidget {
  Signup({super.key});

  // Controllers for text fields
  final controller = Get.put(SignupController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              Material(
                elevation: 4,
                color: AppColors.background,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 1.5,
                    ), // circular border
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.primary,
                    ),
                    onPressed: () => Get.back(),
                  ),
                ),
              ),

              const SizedBox(height: 5),

              // Title
              const Text(
                "Create An Account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Sign up as Owner",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Please fill in the details below.",
                style: TextStyle(color: AppColors.hint),
              ),
              const SizedBox(height: 25),

              // Input Fields (from utils)
              SignUpTextfield(
                label: "Email",
                hint: "Enter your email",
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              SignUpTextfield(
                label: "Username",
                hint: "Choose a username",
                controller: controller.usernameController,
              ),
              Row(
                children: [
                  Expanded(
                    child: SignUpTextfield(
                      label: "First Name",
                      hint: "Enter first name",
                      controller: controller.firstNameController,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SignUpTextfield(
                      label: "Last Name",
                      hint: "Enter last name",
                      controller: controller.lastNameController,
                    ),
                  ),
                ],
              ),
              SignUpTextfield(
                label: "Phone Number",
                hint: "Enter your phone number",
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
              ),
              SignUpTextfield(
                label: "Address",
                hint: "Enter your address",
                controller: controller.addressController,
              ),
              SignUpTextfield(
                label: "Password",
                hint: "Enter your password",
                controller: controller.passwordController,
                obscureText: true,
              ),
              const SizedBox(height: 25),

              // Sign Up button
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.signupUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Sign Up",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Go to Sign In
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account?",
                    style: TextStyle(color: AppColors.hint),
                  ),
                  TextButton(
                    onPressed: () => Get.offNamed(AppRoutes.signin),
                    child: const Text(
                      "Sign In",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
