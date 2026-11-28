import 'package:customer_gold_app/Model/view_model.dart';
import 'package:customer_gold_app/controller/list_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final loanViewProvider = Provider<viewloanController>(
  (ref) => viewloanController(),
);

final viewLoanProvider = FutureProvider.autoDispose<List<ViewLoanModel>>((
  ref,
) async {
  return ref.read(loanViewProvider).fetchLoan();
});
