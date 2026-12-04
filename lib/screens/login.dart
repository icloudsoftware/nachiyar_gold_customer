import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/provider/auth_provider.dart';
import 'package:customer_gold_app/screens/otp_screen.dart';
import 'package:customer_gold_app/services/update_service.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sizer/sizer.dart';

class Login extends HookConsumerWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings(ref.watch(languageProvider));
    final selectedTab = useState<int>(0); // 0 = Login, 1 = Create New
    final hidePassword = useState<bool>(true);
    final paswordController = useTextEditingController();
    final phoneController = useTextEditingController();
    final createPhoneController = useTextEditingController();

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        UpdateService.checkForUpdate(context: context);
      });
      return null;
    }, []);

    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: NachiyarColors.paper,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// Modern Curved Royal Sapphire Hero Banner
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      6.w,
                      topInset + 3.5.h,
                      6.w,
                      8.5.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          NachiyarColors.navyDeep,
                          NachiyarColors.navyMid,
                          NachiyarColors.royalDeep,
                          NachiyarColors.royalMid,
                        ],
                        stops: [0.0, 0.35, 0.72, 1.0],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(36),
                      ),
                      border: const Border(
                        bottom: BorderSide(
                          color: NachiyarColors.gold,
                          width: 2.5,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NachiyarColors.navyDeep.withValues(
                            alpha: 0.30,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: const LanguageTogglePill(),
                        ),
                        SizedBox(height: 0.5.h),
                        GoldAuraPulse(
                          padding: EdgeInsets.all(2.w),
                          glowOpacity: 0.30,
                          child: Image.asset(
                            'assets/images/NpLogo_transparent.png',
                            height: 15.5.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 7.w,
                              height: 1.5,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    NachiyarColors.goldVibrant,
                                  ],
                                ),
                              ),
                            ),
                            Flexible(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.5.w,
                                ),
                                child: Text(
                                  s.appTagline,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: GoogleFonts.marcellus(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                    color: NachiyarColors.goldCard,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 7.w,
                              height: 1.5,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    NachiyarColors.goldVibrant,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Twinkling gold sparkles & dust inside hero
                  const Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(36),
                      ),
                      child: FloatingGoldParticles(count: 16, maxOpacity: 0.65),
                    ),
                  ),
                  // Subtle decorative glassy circles
                  Positioned(
                    top: -30,
                    right: -25,
                    child: IgnorePointer(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: NachiyarColors.goldBright.withValues(
                            alpha: 0.08,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    left: -35,
                    child: IgnorePointer(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: NachiyarColors.royalHi.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              /// Floating Overlapping Auth Card
              Transform.translate(
                offset: Offset(0, -4.5.h),
                child: GoldEntrance(
                  delay: const Duration(milliseconds: 100),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(5.w, 3.h, 5.w, 3.2.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: NachiyarColors.goldBorder,
                        width: 1.3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NachiyarColors.royalDeep.withValues(
                            alpha: 0.12,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Two-Tab Switcher: Login | Create New
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: NachiyarColors.cream,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: NachiyarColors.line),
                          ),
                          child: Row(
                            children: [
                              _buildTabButton(
                                title: s.login,
                                isSelected: selectedTab.value == 0,
                                onTap: () => selectedTab.value = 0,
                              ),
                              _buildTabButton(
                                title: s.createNew,
                                isSelected: selectedTab.value == 1,
                                onTap: () => selectedTab.value = 1,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 3.h),

                        if (selectedTab.value == 0) ...[
                          /// ---------------- LOGIN TAB ----------------
                          _buildInputField(
                            keyboardType: TextInputType.phone,
                            controller: phoneController,
                            hint: s.phoneNumber,
                            icon: Icons.phone_android_rounded,
                          ),
                          SizedBox(height: 2.h),
                          _buildInputField(
                            controller: paswordController,
                            hint: s.password,
                            icon: Icons.lock_outline_rounded,
                            keyboardType: TextInputType.text,
                            isPassword: hidePassword.value,
                            suffixIcon: IconButton(
                              icon: Icon(
                                hidePassword.value
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: NachiyarColors.inkMuted,
                                size: 19.sp,
                              ),
                              onPressed:
                                  () =>
                                      hidePassword.value = !hidePassword.value,
                            ),
                          ),
                          SizedBox(height: 3.2.h),
                          Consumer(
                            builder: (context, ref, child) {
                              final loginState = ref.watch(loginProvider);
                              final loginController = ref.read(
                                loginProvider.notifier,
                              );

                              return GestureDetector(
                                onTap:
                                    loginState.isLoading
                                        ? null
                                        : () {
                                          FocusScope.of(context).unfocus();
                                          final password =
                                              paswordController.text.trim();
                                          final mobile =
                                              phoneController.text.trim();

                                          loginController.loginUser(
                                            mobile: mobile,
                                            password: password,
                                            context: context,
                                          );
                                        },
                                child: GoldShimmerSweep(
                                  borderRadius: BorderRadius.circular(15),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: double.infinity,
                                    alignment: Alignment.center,
                                    constraints: BoxConstraints(minHeight: 6.h),
                                    decoration: BoxDecoration(
                                      gradient:
                                          loginState.isLoading
                                              ? NachiyarGradients.royalHero
                                              : NachiyarGradients.goldButton,
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(
                                        color:
                                            loginState.isLoading
                                                ? NachiyarColors.gold
                                                : NachiyarColors.goldDeep,
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (loginState.isLoading
                                                  ? NachiyarColors.royalDeep
                                                  : NachiyarColors.gold)
                                              .withValues(alpha: 0.40),
                                          blurRadius: 14,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child:
                                        loginState.isLoading
                                            ? const Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 4,
                                              ),
                                              child: GoldButtonLoader(
                                                color:
                                                    NachiyarColors.goldBright,
                                                accentColor:
                                                    NachiyarColors.goldCream,
                                                dotSize: 8.5,
                                              ),
                                            )
                                            : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    s.login,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        GoogleFonts.hindMadurai(
                                                          color:
                                                              NachiyarColors
                                                                  .ink,
                                                          fontSize: 16.sp,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(width: 2.w),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  color: NachiyarColors.ink,
                                                  size: 20,
                                                ),
                                              ],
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
                              color: NachiyarColors.magentaTint,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: NachiyarColors.magentaLine,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: NachiyarColors.magenta.withValues(
                                      alpha: 0.12,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.info_outline_rounded,
                                    color: NachiyarColors.magenta,
                                    size: 18,
                                  ),
                                ),
                                SizedBox(width: 2.5.w),
                                Expanded(
                                  child: Text(
                                    s.createNewInfo,
                                    style: GoogleFonts.hindMadurai(
                                      fontSize: 13.sp,
                                      color: NachiyarColors.magentaDeep,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 2.4.h),
                          _buildInputField(
                            keyboardType: TextInputType.phone,
                            controller: createPhoneController,
                            hint: s.registeredPhone,
                            icon: Icons.phone_android_rounded,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                          ),
                          SizedBox(height: 3.2.h),
                          GestureDetector(
                            onTap: () {
                              final mobile = createPhoneController.text.trim();
                              if (mobile.length < 10) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      s.validPhoneError,
                                      style: GoogleFonts.hindMadurai(),
                                    ),
                                    backgroundColor: NachiyarColors.error,
                                  ),
                                );
                                return;
                              }

                              // TODO: Check existing customer API & trigger DLT OTP here
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => OtpScreen(phoneNumber: mobile),
                                ),
                              );
                            },
                            child: GoldShimmerSweep(
                              borderRadius: BorderRadius.circular(15),
                              child: Container(
                                width: double.infinity,
                                alignment: Alignment.center,
                                constraints: BoxConstraints(minHeight: 6.h),
                                decoration: BoxDecoration(
                                  gradient: NachiyarGradients.goldButton,
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: NachiyarColors.goldDeep,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: NachiyarColors.gold.withValues(
                                        alpha: 0.40,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        s.sendOtp,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.hindMadurai(
                                          color: NachiyarColors.ink,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: NachiyarColors.ink,
                                      size: 20,
                                    ),
                                  ],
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
            ],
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
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(vertical: 1.4.h),
          decoration: BoxDecoration(
            gradient: isSelected ? NachiyarGradients.royalHero : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: NachiyarColors.royalDeep.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                    : null,
          ),
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                style: GoogleFonts.hindMadurai(
                  fontSize: 14.5.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color:
                      isSelected
                          ? NachiyarColors.goldCard
                          : NachiyarColors.inkMuted,
                ),
              ),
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
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.hindMadurai(
        color: NachiyarColors.ink,
        fontSize: 15.sp,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.hindMadurai(
          color: NachiyarColors.inkMuted,
          fontSize: 14.5.sp,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 10, right: 8),
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NachiyarColors.cream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: NachiyarColors.goldBorder),
            ),
            child: Icon(icon, color: NachiyarColors.royalDeep, size: 18.sp),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 56, minHeight: 40),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: NachiyarColors.line,
            width: 1.3,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: NachiyarColors.royalMid,
            width: 1.8,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: NachiyarColors.paper,
        contentPadding: EdgeInsets.symmetric(vertical: 1.9.h, horizontal: 3.w),
      ),
    );
  }
}
