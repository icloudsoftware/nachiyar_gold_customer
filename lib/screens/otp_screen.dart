import 'dart:async';
import 'package:customer_gold_app/screens/create_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sizer/sizer.dart';

class OtpScreen extends HookWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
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
                    'Verify OTP',
                    style: GoogleFonts.poppins(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Enter the 6-digit OTP sent to\n+91 $phoneNumber',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5.sp,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    controller: pinController,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.fade,
                    animationDuration: const Duration(milliseconds: 250),
                    errorAnimationController: errorController,
                    enableActiveFill: true,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(10),
                      fieldHeight: 6.2.h,
                      fieldWidth: 11.5.w,
                      activeFillColor: const Color(0xFFFFF7ED),
                      inactiveFillColor: const Color(0xFFF8FAFC),
                      selectedFillColor: Colors.white,
                      activeColor: const Color(0xFFF29C38),
                      inactiveColor: Colors.grey.shade300,
                      selectedColor: const Color(0xFF3338A0),
                    ),
                    onChanged: (_) {},
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Didn't receive OTP? ",
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          color: Colors.grey.shade600,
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
                                        'OTP resent to +91 $phoneNumber',
                                        style: GoogleFonts.poppins(),
                                      ),
                                      backgroundColor: Colors.green.shade600,
                                    ),
                                  );
                                }
                                : null,
                        child: Text(
                          secondsRemaining.value > 0
                              ? 'Resend in ${secondsRemaining.value}s'
                              : 'Resend OTP',
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color:
                                secondsRemaining.value > 0
                                    ? Colors.grey.shade500
                                    : const Color(0xFF3338A0),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  GestureDetector(
                    onTap: () {
                      final otp = pinController.text.trim();
                      if (otp.length < 6) {
                        errorController.add(ErrorAnimationType.shake);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please enter the 6-digit OTP',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red.shade600,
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
                        'Verify & Continue',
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
}
