// providers.dart
import 'package:customer_gold_app/Model/dash_model.dart';
import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:customer_gold_app/state/dash_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashProvider = StateProvider<Dashmodel1?>((ref) => null);
final dashProvider2 = StateProvider<List<Details>>((ref) => []);

final dashboardControllerProvider = StateNotifierProvider<DashboardController, DashboardState>(
  (ref) => DashboardController(ref),
);