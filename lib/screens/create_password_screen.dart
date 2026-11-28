import 'package:customer_gold_app/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class CreatePasswordScreen extends HookWidget {
  final String phoneNumber;

  const CreatePasswordScreen({super.key, required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    final newPasswordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();
    final hideNewPassword = useState<bool>(true);
    final hideConfirmPassword = useState<bool>(true);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/NpLogo.png',
                    height: 16.h,
                    width: 16.h,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Create Password',
                    style: GoogleFonts.poppins(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  Text(
                    'Set a new login password for\n+91 $phoneNumber',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5.sp,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  _buildPasswordField(
                    controller: newPasswordController,
                    hint: 'New Password',
                    obscureText: hideNewPassword.value,
                    onToggleVisibility:
                        () => hideNewPassword.value = !hideNewPassword.value,
                  ),
                  SizedBox(height: 2.h),
                  _buildPasswordField(
                    controller: confirmPasswordController,
                    hint: 'Confirm Password',
                    obscureText: hideConfirmPassword.value,
                    onToggleVisibility:
                        () =>
                            hideConfirmPassword.value =
                                !hideConfirmPassword.value,
                  ),
                  SizedBox(height: 4.h),
                  GestureDetector(
                    onTap: () {
                      final newPass = newPasswordController.text.trim();
                      final confirmPass = confirmPasswordController.text.trim();

                      if (newPass.isEmpty || confirmPass.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please fill in both password fields',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red.shade600,
                          ),
                        );
                        return;
                      }

                      if (newPass.length < 4) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Password must be at least 4 characters',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red.shade600,
                          ),
                        );
                        return;
                      }

                      if (newPass != confirmPass) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Passwords do not match',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red.shade600,
                          ),
                        );
                        return;
                      }

                      // TODO: Call create password API with phoneNumber & newPass
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Password created successfully! Please login.',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: Colors.green.shade600,
                        ),
                      );

                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const Login()),
                        (route) => false,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      constraints: BoxConstraints(minHeight: 5.5.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFC79535),
                            Color(0xFFF29C38),
                            Color(0xFFC79535),
                          ],
                          stops: [0.0, 0.5, 1.0],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Save Password',
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(color: Colors.black, fontSize: 15.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 15.sp),
        prefixIcon: Icon(
          Icons.lock_outline,
          color: const Color(0xFFFF9C3D),
          size: 18.sp,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade600,
          ),
          onPressed: onToggleVisibility,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFFF9C3D)),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFFF9C3D), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      ),
    );
  }
}
