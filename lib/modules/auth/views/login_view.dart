import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';



class LoginView extends StatelessWidget {
  LoginView({super.key});

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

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

        child: Padding(

          padding: const EdgeInsets.all(24),

          child: SingleChildScrollView(
            child: Column(
            
              crossAxisAlignment:
                  CrossAxisAlignment.start,
            
              children: [
            
                const SizedBox(height: 50),
            
                const Text(
            
                  "Welcome Back 👋",
            
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            
                const SizedBox(height: 10),
            
                Text(
            
                  "Login to continue shopping",
            
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                  ),
                ),
            
                const SizedBox(height: 40),
            
                TextField(
            
                  controller: emailController,
            
                  decoration: InputDecoration(
            
                    hintText: "Email",
            
                    filled: true,
            
                    fillColor: Colors.white,
            
                    border: OutlineInputBorder(
            
                      borderRadius:
                          BorderRadius.circular(18),
            
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
            
                const SizedBox(height: 20),
            
                TextField(
            
                  controller: passwordController,
            
                  obscureText: true,
            
                  decoration: InputDecoration(
            
                    hintText: "Password",
            
                    filled: true,
            
                    fillColor: Colors.white,
            
                    border: OutlineInputBorder(
            
                      borderRadius:
                          BorderRadius.circular(18),
            
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
            
                const SizedBox(height: 30),
            
                SizedBox(
            
                  width: double.infinity,
                  height: 60,
            
                  child: GetBuilder<AuthController>(
  builder: (controller) {
                    return ElevatedButton(
            
                      onPressed: () {
            
                        controller.login(
                          email:
                              emailController.text.trim(),
            
                          password:
                              passwordController.text,
                        );
                      },
            
                      style: ElevatedButton.styleFrom(
            
                        backgroundColor:
                            Colors.green,
            
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                      ),
            
                      child: controller.isLoading
            
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
            
                          : const Text(
            
                              "Login",
            
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                    );
                  }),
                ),
            
                const SizedBox(height: 20),
            
                Row(
            
                  mainAxisAlignment:
                      MainAxisAlignment.center,
            
                  children: [
            
                    const Text(
                      "Don't have an account?",
                    ),
            
                    TextButton(
            
                      onPressed: () {
            
                        Get.toNamed('/signup');
                      },
            
                      child: const Text("Signup"),
                    ),
            
                  ],
                ),
            
              ],
            ),
          ),
        ),
      ),
    );
  }
}