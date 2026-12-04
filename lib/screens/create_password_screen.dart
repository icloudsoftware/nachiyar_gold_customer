import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/screens/login.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sizer/sizer.dart';

class CreatePasswordScreen extends HookConsumerWidget {
  final String phoneNumber;

  const CreatePasswordScreen({super.key, required this.phoneNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings(ref.watch(languageProvider));
    final newPasswordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();
    final hideNewPassword = useState<bool>(true);
    final hideConfirmPassword = useState<bool>(true);

    return Scaffold(
      backgroundColor: NachiyarColors.paper,
      appBar: NachiyarTheme.appBar(
        title: s.createPassword,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: NachiyarColors.goldCard),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageTogglePill(compact: true)),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
              child: Container(
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: NachiyarColors.goldBorder,
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: NachiyarColors.royalDeep.withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/NpLogo_transparent.png',
                      height: 13.h,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(height: 1.5.h),
                    Text(
                      s.createPassword,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.marcellus(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.bold,
                        color: NachiyarColors.royalDeep,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Text(
                      s.setNewPasswordFor(phoneNumber),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.hindMadurai(
                        fontSize: 13.5.sp,
                        color: NachiyarColors.inkMuted,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 3.5.h),
                    _buildPasswordField(
                      controller: newPasswordController,
                      hint: s.newPassword,
                      obscureText: hideNewPassword.value,
                      onToggleVisibility:
                          () => hideNewPassword.value = !hideNewPassword.value,
                    ),
                    SizedBox(height: 2.h),
                    _buildPasswordField(
                      controller: confirmPasswordController,
                      hint: s.confirmPassword,
                      obscureText: hideConfirmPassword.value,
                      onToggleVisibility:
                          () =>
                              hideConfirmPassword.value =
                                  !hideConfirmPassword.value,
                    ),
                    SizedBox(height: 3.5.h),
                    GestureDetector(
                      onTap: () {
                        final newPass = newPasswordController.text.trim();
                        final confirmPass =
                            confirmPasswordController.text.trim();

                        if (newPass.isEmpty || confirmPass.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.fillBothPasswords,
                                style: GoogleFonts.hindMadurai(),
                              ),
                              backgroundColor: NachiyarColors.error,
                            ),
                          );
                          return;
                        }

                        if (newPass.length < 4) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.minPasswordLen,
                                style: GoogleFonts.hindMadurai(),
                              ),
                              backgroundColor: NachiyarColors.error,
                            ),
                          );
                          return;
                        }

                        if (newPass != confirmPass) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.passwordsMismatch,
                                style: GoogleFonts.hindMadurai(),
                              ),
                              backgroundColor: NachiyarColors.error,
                            ),
                          );
                          return;
                        }

                        // TODO: Call create password API with phoneNumber & newPass
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.passwordCreated,
                              style: GoogleFonts.hindMadurai(),
                            ),
                            backgroundColor: NachiyarColors.success,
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
                        constraints: BoxConstraints(minHeight: 5.8.h),
                        decoration: BoxDecoration(
                          gradient: NachiyarGradients.goldButton,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: NachiyarColors.goldDeep,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: NachiyarColors.gold.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            s.savePassword,
                            style: GoogleFonts.hindMadurai(
                              color: NachiyarColors.ink,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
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
      style: GoogleFonts.hindMadurai(
        color: NachiyarColors.ink,
        fontSize: 15.sp,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.hindMadurai(
          color: NachiyarColors.inkMuted,
          fontSize: 15.sp,
        ),
        prefixIcon: Icon(
          Icons.lock_outline,
          color: NachiyarColors.goldText,
          size: 18.sp,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: NachiyarColors.inkMuted,
          ),
          onPressed: onToggleVisibility,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: NachiyarColors.goldBorder,
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: NachiyarColors.royalMid,
            width: 1.8,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: NachiyarColors.paper,
        contentPadding: EdgeInsets.symmetric(vertical: 1.9.h, horizontal: 3.w),
      ),
    );
  }
}
