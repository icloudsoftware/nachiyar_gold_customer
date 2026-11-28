
import 'package:customer_gold_app/Model/dash_model.dart';

class DashboardState {
  final Dashmodel1? dash;
  final String errorMessage;

  const DashboardState({
    this.dash,
    this.errorMessage = '',
  });

  DashboardState copyWith({
    Dashmodel1? dash,
    String? errorMessage,
  }) {
    return DashboardState(
      dash: dash ?? this.dash,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
} 