import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:easy_url_launcher/easy_url_launcher.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';
import 'package:customer_gold_app/helper/logger.dart';

class UpdateService {
  static const String _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.nachiyar.app';

  /// Prevent multiple update dialogs from popping up simultaneously
  static bool _isDialogShowing = false;

  /// Checks for in-app updates on Android and prompts the user if an update is available.
  static Future<void> checkForUpdate({
    BuildContext? context,
    bool isForceUpdate = false,
  }) async {
    // In-App Updates are only supported on Android via Google Play Store
    if (!Platform.isAndroid) return;

    try {
      logger.i("Checking for app updates via Play Store...");
      final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        logger.i(
            "Update available! Available version code: ${updateInfo.availableVersionCode}");

        final ctx = context ?? Get.context;
        if (ctx != null && !_isDialogShowing) {
          _showUpdateDialog(ctx, updateInfo, isForceUpdate: isForceUpdate);
        } else if (updateInfo.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate();
        }
      } else {
        logger.i("App is up-to-date.");
      }
    } catch (e) {
      // In debug mode or if installed outside Play Store, checkForUpdate() throws an exception.
      // We log it and fail silently to avoid interrupting the user experience.
      logger.w("In-app update check failed or not supported in this environment: $e");
    }
  }

  /// Opens Google Play Store directly as fallback
  static Future<void> openPlayStore() async {
    try {
      await EasyLauncher.url(url: _playStoreUrl);
    } catch (e) {
      logger.e("Could not launch Play Store URL: $e");
    }
  }

  /// Displays a customized premium update dialog matching the app's gold theme
  static void _showUpdateDialog(
    BuildContext context,
    AppUpdateInfo updateInfo, {
    bool isForceUpdate = false,
  }) {
    _isDialogShowing = true;

    showDialog(
      context: context,
      barrierDismissible: !isForceUpdate,
      builder: (BuildContext dialogContext) {
        return PopScope(
          canPop: !isForceUpdate,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFF29C38).withValues(alpha: 0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF29C38).withValues(alpha: 0.2),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Icon / Logo with gradient halo
                  Container(
                    width: 18.w,
                    height: 18.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF29C38), Color(0xFFFFD700)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF29C38).withValues(alpha: 0.45),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: Colors.black,
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 2.h),

                  // Title
                  Text(
                    'Update Available!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 1.h),

                  // Subtitle / Description
                  Text(
                    'A new and improved version of Nachiyar Gold Finance is available on Google Play Store. Please update the app to continue.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 3.h),

                  // "Update Now" Button
                  Container(
                    width: double.infinity,
                    height: 5.5.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFC79535),
                          Color(0xFFF29C38),
                          Color(0xFFC79535),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        _isDialogShowing = false;
                        Navigator.of(dialogContext).pop();
                        try {
                          if (updateInfo.immediateUpdateAllowed) {
                            await InAppUpdate.performImmediateUpdate();
                          } else if (updateInfo.flexibleUpdateAllowed) {
                            await InAppUpdate.startFlexibleUpdate();
                            await InAppUpdate.completeFlexibleUpdate();
                          } else {
                            await openPlayStore();
                          }
                        } catch (e) {
                          logger.e(
                              "In-app update trigger failed, falling back to Play Store URL: $e");
                          await openPlayStore();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Update Now',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),

                  if (!isForceUpdate) ...[
                    SizedBox(height: 1.h),
                    // "Later" / Dismiss Button
                    TextButton(
                      onPressed: () {
                        _isDialogShowing = false;
                        Navigator.of(dialogContext).pop();
                      },
                      child: Text(
                        'Later',
                        style: GoogleFonts.poppins(
                          fontSize: 11.sp,
                          color: Colors.white54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      _isDialogShowing = false;
    });
  }
}
