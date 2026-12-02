import 'dart:async';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import 'login.dart';
import 'dashboard.dart';
import 'otp_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => isLoggedIn ? const Dashboard() : const Login(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              NachiyarColors.navyDeep,
              NachiyarColors.royalDeep,
              NachiyarColors.royalMid,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: FloatingGoldParticles(count: 24, maxOpacity: 0.72),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// LOGO (Transparent PNG with breathing golden aura)
                    GoldEntrance(
                      duration: const Duration(milliseconds: 700),
                      offsetY: 22,
                      child: GoldAuraPulse(
                        padding: EdgeInsets.all(3.w),
                        glowOpacity: 0.34,
                        child: Image.asset(
                          'assets/images/NpLogo_transparent.png',
                          height: 22.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    SizedBox(height: 2.2.h),

                    const AnimatedGoldDivider(widthFactor: 0.52, height: 1.8),

                    SizedBox(height: 2.h),

                    /// APP NAME (GRADIENT + GOLD SHIMMER SWEEP)
                    GoldEntrance(
                      delay: const Duration(milliseconds: 220),
                      duration: const Duration(milliseconds: 650),
                      child: GoldShimmerSweep(
                        duration: const Duration(milliseconds: 2400),
                        borderRadius: BorderRadius.circular(8),
                        opacity: 0.45,
                        child: ShaderMask(
                          shaderCallback:
                              (bounds) => const LinearGradient(
                                colors: [
                                  NachiyarColors.goldCream,
                                  NachiyarColors.goldVibrant,
                                  NachiyarColors.gold,
                                ],
                              ).createShader(bounds),
                          child: Text(
                            'Nachiyar Gold Finance Pvt Ltd',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.marcellus(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
