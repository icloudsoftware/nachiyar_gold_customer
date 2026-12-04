import 'dart:async';
import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/screens/create_password_screen.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sizer/sizer.dart';

class OtpScreen extends HookConsumerWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings(ref.watch(languageProvider));
    final errorController = useMemoized(
      () => StreamController<ErrorAnimationType>(),
    );
    final pinController = useTextEditingController();
    final secondsRemaining = useState<int>(30);

    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (secondsRemaining.value > 0) {
          secondsRemaining.value--;
        } else {
          t.cancel();
        }
      });

      return () {
        timer.cancel();
        errorController.close();
      };
    }, []);

    return Scaffold(
      backgroundColor: NachiyarColors.paper,
      appBar: NachiyarTheme.appBar(
        title: s.verifyOtp,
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
                      s.verifyOtp,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.marcellus(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.bold,
                        color: NachiyarColors.royalDeep,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      s.enterOtpSentTo(phoneNumber),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.hindMadurai(
                        fontSize: 13.5.sp,
                        color: NachiyarColors.inkMuted,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 3.5.h),
                    PinCodeTextField(
                      appContext: context,
                      length: 6,
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      animationDuration: const Duration(milliseconds: 250),
                      errorAnimationController: errorController,
                      enableActiveFill: true,
                      textStyle: GoogleFonts.hindMadurai(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: NachiyarColors.royalDeep,
                      ),
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(10),
                        fieldHeight: 6.2.h,
                        fieldWidth: 11.w,
                        activeFillColor: NachiyarColors.cream,
                        inactiveFillColor: NachiyarColors.paper,
                        selectedFillColor: Colors.white,
                        activeColor: NachiyarColors.gold,
                        inactiveColor: NachiyarColors.line,
                        selectedColor: NachiyarColors.royalMid,
                      ),
                      onChanged: (_) {},
                    ),
                    SizedBox(height: 2.h),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          s.didntReceiveOtp,
                          style: GoogleFonts.hindMadurai(
                            fontSize: 13.sp,
                            color: NachiyarColors.inkMuted,
                          ),
                        ),
                        GestureDetector(
                          onTap:
                              secondsRemaining.value == 0
                                  ? () {
                                    // TODO: Trigger resend DLT OTP API here
                                    secondsRemaining.value = 30;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          s.otpResentTo(phoneNumber),
                                          style: GoogleFonts.hindMadurai(),
                                        ),
                                        backgroundColor: NachiyarColors.success,
                                      ),
                                    );
                                  }
                                  : null,
                          child: Text(
                            secondsRemaining.value > 0
                                ? s.resendIn(secondsRemaining.value)
                                : s.resendOtp,
                            style: GoogleFonts.hindMadurai(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                              color:
                                  secondsRemaining.value > 0
                                      ? NachiyarColors.inkMuted
                                      : NachiyarColors.magenta,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.5.h),
                    GestureDetector(
                      onTap: () {
                        final otp = pinController.text.trim();
                        if (otp.length < 6) {
                          errorController.add(ErrorAnimationType.shake);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.enterSixDigitOtp,
                                style: GoogleFonts.hindMadurai(),
                              ),
                              backgroundColor: NachiyarColors.error,
                            ),
                          );
                          return;
                        }

                        // TODO: Verify DLT OTP with backend here
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => CreatePasswordScreen(
                                  phoneNumber: phoneNumber,
                                ),
                          ),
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
                            s.verifyAndContinue,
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
}
