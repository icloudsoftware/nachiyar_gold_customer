import 'dart:async';
import 'package:bot_toast/bot_toast.dart' show BotToast;
import 'package:customer_gold_app/Model/dash_model.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/helper/logger.dart';
import 'package:customer_gold_app/services/api_service.dart';
import 'package:customer_gold_app/state/dash_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final dashProvider = StateProvider<Dashmodel1?>((ref) => null);
final dashProvider2 = StateProvider<List<Details>>((ref) => []);

class DashboardController extends StateNotifier<DashboardState> {
  DashboardController(this.ref) : super(const DashboardState());

  final Ref ref;

  Future<void> fetchDashboardData(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mobile = prefs.getString('Mobile') ?? '';
      final mfin = prefs.getString('Mfin') ?? '';

      if (mobile.isEmpty) {
        BotToast.showText(text: "User not logged in");
        return;
      }

      final response = await ApiServices.post(
        slug: ApiConstant.DASHBOARD,
        body: {"process": "dashboard", "mfin": mfin, "pno": mobile},
      ).timeout(const Duration(seconds: 15));

      if (response['success'] == true) {
        final dashModel = Dashmodel1.fromJson(response);
        final details = dashModel.customer?.details ?? [];

        if (details.isNotEmpty && (details.first.name ?? '').isNotEmpty) {
          if ((prefs.getString('Name') ?? '').isEmpty) {
            await prefs.setString('Name', details.first.name!);
          }
        }

        // Update providers
        ref.read(dashProvider.notifier).state = dashModel;
        ref.read(dashProvider2.notifier).state = details;
      } else {
        BotToast.showText(
          text: response['message']?.toString() ?? "Data load failed",
        );
      }
    } catch (_) {
      logger.e('Dashboard fetch failed');
      BotToast.showText(text: "Unable to load dashboard. Please try again.");
    }
  }
}
