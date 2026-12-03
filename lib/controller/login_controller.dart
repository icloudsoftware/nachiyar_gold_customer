import 'package:customer_gold_app/Model/login_model.dart';
import 'package:customer_gold_app/screens/dashboard.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/helper/logger.dart';
import 'package:customer_gold_app/services/api_service.dart';
import 'package:customer_gold_app/state/login_state.dart';
import 'package:flutter/material.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

final userProvider = StateProvider<Loginmodel?>((ref) => null);

class LoginController extends StateNotifier<LoginState> {
  LoginController(this.ref) : super(const LoginState());

  final Ref ref;
  Future<void> loginUser({
    required String password,
    required String mobile,
    required BuildContext context,
    // required String email, required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (password.isEmpty ||
        mobile.isEmpty ||
        mobile.length != 10 ||
        !RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
      BotToast.showText(
        text: "Please enter valid name and 10-digit mobile number.",
        contentColor: Colors.red.withOpacity(0.8),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
      return;
    }

    // Start loading indicator
    state = state.copyWith(isLoading: true, errorMessage: '');

    try {
      // Prepare request body (never log credentials)
      final body = {"user": "login", "pno": mobile, "pwd": password};

      final response = await ApiServices.post(
        slug: ApiConstant.LOGIN,
        body: body,
      );

      if (response['success'] == true) {
        await prefs.setString('Mobile', response['pno']?.toString() ?? '');
        await prefs.setString('Name', response['name']?.toString() ?? '');
        await prefs.setString('Mfin', response['mfin']?.toString() ?? '');
        await prefs.setString('Hpl', response['hpl']?.toString() ?? '');
        await prefs.setBool('isLoggedIn', true);
        final loginModel = Loginmodel.fromJson(response);
        ref.read(userProvider.notifier).state = loginModel;
        // Reset loading state before navigation
        state = state.copyWith(isLoading: false);
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Dashboard()),
          );
        }
      } else {
        final message =
            response['message']?.toString() ??
            "Please enter valid name and 10-digit phone number";
        BotToast.showText(
          text: message,
          contentColor: Colors.red.withValues(alpha: 0.85),
          textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
        );
        // Reset loading state on error
        state = state.copyWith(isLoading: false, errorMessage: message);
      }
    } catch (e) {
      logger.e("Login request failed");
      BotToast.showText(
        text: "An unexpected error occurred. Please try again.",
        contentColor: Colors.red.withValues(alpha: 0.85),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
      state = state.copyWith(isLoading: false, errorMessage: 'Login failed');
    }
  }
}
