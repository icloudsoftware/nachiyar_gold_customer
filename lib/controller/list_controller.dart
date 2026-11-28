import 'package:customer_gold_app/Model/view_model.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/helper/logger.dart';
import 'package:customer_gold_app/services/api_service.dart';
import 'package:customer_gold_app/state/list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class viewloanController extends StateNotifier<LoanState> {
  viewloanController() : super(const LoanState());

  Future<List<ViewLoanModel>> fetchLoan() async {
    final prefs = await SharedPreferences.getInstance();

    final mfin = prefs.getString('Mfin') ?? '';
    final mobile = prefs.getString('Mobile') ?? '';
    Map<String, dynamic> data = {
      "process": "viewloan",
      "mfin": mfin,
      "pno": mobile,
    };
    logger.e(data);
    print("data's: $data");
    Map<String, dynamic> response = await ApiServices.post(
      slug: ApiConstant.VIEWLOAN,
      body: data,
    );
    if (response['success']) {
      logger.w(response);
      final List list = response['data'] ?? [];
      return list.map((e) => ViewLoanModel.fromJson(e)).toList();
    } else {
      logger.e(response);
      throw Exception('Failed to fetch loan data');
    }
  }
}
