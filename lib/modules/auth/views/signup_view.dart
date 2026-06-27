import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';

class SignupView extends StatelessWidget {
  SignupView({super.key});

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      backgroundColor: const Color(0xFFF8F8F8),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // const SizedBox(height: 10),

              const Text(
                "Create Account 🚀",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Signup to start shopping",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 40),

              /// NAME
              buildTextField(
                controller: nameController,
                hint: "Full Name",
                icon: Icons.person,
              ),

              const SizedBox(height: 18),

              /// PHONE
              buildTextField(
                controller: phoneController,
                hint: "Phone Number",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 18),

              /// EMAIL
              buildTextField(
                controller: emailController,
                hint: "Email Address",
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 18),

              /// PASSWORD
              buildTextField(
                controller: passwordController,
                hint: "Password",
                icon: Icons.lock,
                obscureText: true,
              ),

              const SizedBox(height: 18),

              /// CONFIRM PASSWORD
              buildTextField(
                controller: confirmPasswordController,
                hint: "Confirm Password",
                icon: Icons.lock_outline,
                obscureText: true,
              ),

              const SizedBox(height: 30),

              /// SIGNUP BUTTON
              SizedBox(
                width: double.infinity,
                height: 58,

                child: GetBuilder<AuthController>(
  builder: (controller) {
                  return ElevatedButton(
                    onPressed: () {
                      if (passwordController.text !=
                          confirmPasswordController.text) {
                        Get.snackbar(
                          "Error",
                          "Passwords do not match",
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        return;
                      }

                      controller.signup(
                        name: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                        email: emailController.text.trim(),
                        password: passwordController.text,
                      );
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    child: controller.isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            "Signup",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  );
                }),
              ),

              // const SizedBox(height: 30),

              /// DIVIDER
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade400,
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      "OR",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),

              // const SizedBox(height: 25),

              /// GOOGLE BUTTON
              socialButton(
                text: "Continue with Google",
                image:
                    "https://cdn-icons-png.flaticon.com/512/281/281764.png",
                onTap: () {
                  controller.signInWithGoogle();
                },
              ),

              // const SizedBox(height: 15),

              // /// FACEBOOK BUTTON
              // socialButton(
              //   text: "Continue with Facebook",
              //   image:
              //       "https://cdn-icons-png.flaticon.com/512/124/124010.png",
              //   onTap: () {
              //     controller.signInWithFacebook();
              //   },
              // ),

              // const SizedBox(height: 25),

              /// LOGIN
              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const Text(
                    "Already have an account?",
                  ),

                  TextButton(
                    onPressed: () {
                      Get.back();
                    },

                    child: const Text("Login"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// TEXT FIELD WIDGET
  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,

      decoration: InputDecoration(
        hintText: hint,

        prefixIcon: Icon(
          icon,
          color: Colors.green,
        ),

        filled: true,
        fillColor: Colors.white,

        contentPadding: const EdgeInsets.symmetric(
          vertical: 20,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// SOCIAL BUTTON WIDGET
  Widget socialButton({
    required String text,
    required String image,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Image.network(
              image,
              width: 28,
              height: 28,
            ),

            const SizedBox(width: 14),

            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}