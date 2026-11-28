import 'package:customer_gold_app/provider/auth_provider.dart';
import 'package:customer_gold_app/screens/otp_screen.dart';
import 'package:customer_gold_app/services/update_service.dart';
import 'package:customer_gold_app/state/login_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class Login extends HookWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedTab = useState<int>(0); // 0 = Login, 1 = Create New
    final paswordController = useTextEditingController();
    final phoneController = useTextEditingController();
    final createPhoneController = useTextEditingController();

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        UpdateService.checkForUpdate(context: context);
      });
      return null;
    }, []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(5.w),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/NpLogo.png',
                    height: 18.h,
                    width: 18.h,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Secure & Smart Gold Loans',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFF9C3D),
                    ),
                  ),
                  SizedBox(height: 3.5.h),

                  /// Two-Tab Switcher: Login | Create New
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(
                          title: 'Login',
                          isSelected: selectedTab.value == 0,
                          onTap: () => selectedTab.value = 0,
                        ),
                        _buildTabButton(
                          title: 'Create New',
                          isSelected: selectedTab.value == 1,
                          onTap: () => selectedTab.value = 1,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.5.h),

                  if (selectedTab.value == 0) ...[
                    /// ---------------- LOGIN TAB ----------------
                    _buildInputField(
                      keyboardType: TextInputType.phone,
                      controller: phoneController,
                      hint: 'Phone Number',
                      icon: Icons.phone_android,
                    ),
                    SizedBox(height: 2.h),
                    _buildInputField(
                      controller: paswordController,
                      hint: 'Password',
                      icon: Icons.password,
                      keyboardType: TextInputType.text,
                    ),
                    SizedBox(height: 4.h),
                    Consumer(
                      builder: (context, ref, child) {
                        final loginState = ref.watch(loginProvider);
                        final loginController = ref.read(
                          loginProvider.notifier,
                        );
                        // Delay resetting loading state until after build
                        Future.microtask(() {
                          loginController.state = const LoginState();
                        });

                        return GestureDetector(
                          onTap:
                              loginState.isLoading
                                  ? null
                                  : () {
                                    final password =
                                        paswordController.text.trim();
                                    final mobile = phoneController.text.trim();

                                    loginController.loginUser(
                                      mobile: mobile,
                                      password: password,
                                      context: context,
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
                            child:
                                loginState.isLoading
                                    ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.black,
                                      ),
                                    )
                                    : Text(
                                      'Login',
                                      style: GoogleFonts.poppins(
                                        color: Colors.black,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    /// ---------------- CREATE NEW TAB ----------------
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(3.5.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFD97706),
                            size: 20,
                          ),
                          SizedBox(width: 2.5.w),
                          Expanded(
                            child: Text(
                              'Existing customers can enter their registered mobile number to verify via OTP and create a login password.',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5.sp,
                                color: const Color(0xFF92400E),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.5.h),
                    _buildInputField(
                      keyboardType: TextInputType.phone,
                      controller: createPhoneController,
                      hint: 'Registered Phone Number',
                      icon: Icons.phone_android,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    GestureDetector(
                      onTap: () {
                        final mobile = createPhoneController.text.trim();
                        if (mobile.length < 10) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please enter a valid 10-digit phone number',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: Colors.red.shade600,
                            ),
                          );
                          return;
                        }

                        // TODO: Check existing customer API & trigger DLT OTP here
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OtpScreen(phoneNumber: mobile),
                          ),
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
                          'Send OTP',
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 1.4.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3338A0) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: const Color(0xFF3338A0).withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                    : null,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14.5.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.name,
    bool isPassword = false,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(color: Colors.black, fontSize: 15.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 15.sp),
        prefixIcon: Icon(icon, color: const Color(0xFFFF9C3D), size: 18.sp),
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
