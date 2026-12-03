import 'package:customer_gold_app/Model/due_model.dart';
import 'package:customer_gold_app/Model/loan_fullview.dart';
import 'package:customer_gold_app/Model/profile_model.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/services/api_service.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

import '../Model/areaModel.dart';

class FullViewController extends GetxController {

  RxList<LoanFullViewModel> loanViewDetails = <LoanFullViewModel>[].obs;
  RxList<DueList> dueListDetails = <DueList>[].obs;
  RxList<ProfileModel> profileviewData = <ProfileModel>[].obs;
  RxList<FinanceModel> branchList = <FinanceModel>[].obs;

  RxBool isLoading = false.obs;

  /// Clears all cached customer financial records from memory on logout.
  void clearSessionData() {
    loanViewDetails.clear();
    dueListDetails.clear();
    profileviewData.clear();
  }

  // ================= LOAN FULL VIEW =================
  Future<void> LoanFullView({
    String? mfin,
    String? pno,
    String? hpl,
  }) async {
    try {
      isLoading.value = true;

      Map<String, dynamic> data = {
        "process": "loanfullview",
        "mfin": mfin,
        "pno": pno,
        "hpl": hpl,
      };
      Map<String, dynamic> response =
      await ApiServices.post(
        slug: ApiConstant.FULLVIEW,
        body: data,
      );

      if (response['success'] == true) {

        loanViewDetails.value =
            List<Map<String, dynamic>>.from(
              response['customerdetails'] ?? [],
            ).map((json) =>
                LoanFullViewModel.fromJson(json)).toList();

        dueListDetails.value =
            List<Map<String, dynamic>>.from(
              response['duedetails'] ?? [],
            ).map((json) =>
                DueList.fromJson(json)).toList();
      }

    } catch (e) {
      Get.snackbar("Error", "Loan full view failed");
    } finally {
      isLoading.value = false;
    }
  }

  // ================= PROFILE VIEW =================
  Future<void> profileFullView({
    String? mfin,
    String? pno,
    String? hpl,
  }) async {
    try {
      isLoading.value = true;

      final Map<String, dynamic> data = {
        "process": "customer_profile",
        "mfin": mfin,
        "pno": pno,
      };

      final response = await ApiServices.post(
        slug: ApiConstant.PROFILEVIEW,
        body: data,
      );

      if (response['success'] == true) {

        final List<dynamic> rawList =
            response['customerdetails'] ?? [];

        profileviewData.assignAll(
          rawList.map((json) =>
              ProfileModel.fromJson(json)).toList(),
        );
      }

    } catch (e) {
      Get.snackbar("Error", "Profile fetch failed");
    } finally {
      isLoading.value = false;
    }
  }

  // ================= BRANCH PRIORITY SORTING =================
  static int getBranchPriority(FinanceModel branch) {
    final s2 = (branch.name2 ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final s1 = (branch.name ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

    bool matches(String pattern) {
      final p = pattern.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
      return s2.contains(p) || s1.contains(p);
    }

    // 1. Sankarankovil 2 / Sankarankovil II
    if (matches("SANKARANKOVILII") ||
        matches("SANKARANKOVIL2") ||
        matches("SANKARANKOVIL02") ||
        branch.id == "26") {
      return 2;
    }
    // 2. Sankarankovil (Branch 1)
    if (matches("SANKARANKOVIL") || branch.id == "11") {
      return 1;
    }
    // 3. Kovilpatti
    if (matches("KOVILPATTI") || branch.id == "25") {
      return 3;
    }
    // 4. Kadaiyanallur
    if (matches("KADAIYANALLUR") || branch.id == "24") {
      return 4;
    }
    // 5. Test
    if (matches("TEST") || branch.id == "23") {
      return 5;
    }

    return 999;
  }

  // ================= BRANCH LIST =================
  Future<void> areaList() async {
    try {
      isLoading.value = true;

      final Map<String, dynamic> body = {
        "process": "mfinlist",
      };

      final response = await ApiServices.post(
        slug: ApiConstant.mfinlist,
        body: body,
      );

      if (response['success'] == true) {

        final financeResponse =
        FinanceResponseModel.fromJson(response);

        final sortedList = List<FinanceModel>.from(financeResponse.data);
        sortedList.sort((a, b) {
          final pA = getBranchPriority(a);
          final pB = getBranchPriority(b);
          if (pA != pB) return pA.compareTo(pB);
          return (a.name2 ?? a.name ?? '').compareTo(b.name2 ?? b.name ?? '');
        });

        branchList.assignAll(sortedList);

      } else {
        Get.snackbar(
          "Error",
          response['message'] ??
              "Something went wrong",
        );
      }

    } catch (e) {
      Get.snackbar("Error", "Branch fetch failed");
    } finally {
      isLoading.value = false;
    }
  }
}