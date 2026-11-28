import 'package:customer_gold_app/controller/login_controller.dart';
import 'package:customer_gold_app/state/login_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final loginProvider = StateNotifierProvider<LoginController, LoginState>(
  (ref) => LoginController(ref),
);
