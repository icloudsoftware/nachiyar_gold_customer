import 'package:customer_gold_app/screens/view_customer/full_view_cus.dart';
import 'package:customer_gold_app/provider/list_provider.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class CustomerListScreen extends HookConsumerWidget {
  CustomerListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loanListAsync = ref.watch(viewLoanProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: NachiyarColors.paper,
        appBar: NachiyarTheme.appBar(title: 'Customer Loans'),

        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: NachiyarGradients.pageBackground,
          ),
          child: loanListAsync.when(
            data: (loans) {
              final activeLoans =
                  loans
                      .where((e) => e.status?.toLowerCase() == 'active')
                      .toList();

              return _buildLoanList(context, activeLoans);
            },
            error:
                (e, _) => Center(
                  child: Text(
                    'Error: $e',
                    style: GoogleFonts.hindMadurai(
                      color: NachiyarColors.error,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
            loading: () => const Center(child: NachiyarGoldLoader()),
          ),
        ),
      ),
    );
  }

  Widget _buildLoanList(BuildContext context, List loans) {
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('animations/Empty.json', height: 25.h),
            SizedBox(height: 2.h),
            Text(
              'No loans found',
              style: GoogleFonts.poppins(fontSize: 14.sp, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(4.w),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];

        return GoldEntrance(
          delay: Duration(milliseconds: (index * 65).clamp(0, 260)),
          child: GestureDetector(
          onTap: () async {
            final prefs = await SharedPreferences.getInstance();
            var mfin = prefs.getString('Mfin');
            var pno = prefs.getString('Mobile');

            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) =>
                        CustomerFullView(hpl: loan.hpl, mfin: mfin, pno: pno),
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 3.5.w),
            decoration: BoxDecoration(
              gradient: NachiyarGradients.royalHero,
              boxShadow: [
                BoxShadow(
                  color: NachiyarColors.royalDeep.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: NachiyarColors.gold, width: 1.4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: NachiyarGradients.goldHeader,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildDetailChip(
                              'Loan Number:\n${loan.hpl}',
                              maxLines: 2,
                            ),
                            SizedBox(width: 2.w),
                            _buildDetailChip(
                              'Loan Type: ${loan.color ?? 'N/A'}',
                            ),
                            const Spacer(),
                            _buildStatusBadge(loan.status ?? ''),
                          ],
                        ),
                        SizedBox(height: 1.8.h),
                        Divider(
                          color: NachiyarColors.gold.withValues(alpha: 0.30),
                          height: 1,
                        ),
                        SizedBox(height: 1.5.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Loan Amount : ₹ ${loan.hpamount}',
                              style: GoogleFonts.hindMadurai(
                                fontSize: 15.5.sp,
                                color: NachiyarColors.goldCard,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Int : ${double.tryParse(loan.inter)?.toStringAsFixed(2) ?? '0.00'} %',
                              style: GoogleFonts.hindMadurai(
                                fontSize: 15.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 0.8.h),
                        Text(
                          'Branch Name : ${loan.mfin == 'NACHIYAR GOLD FINANCE' ? 'Sankarankovil' : loan.mfin}',
                          style: GoogleFonts.hindMadurai(
                            fontSize: 14.5.sp,
                            color: NachiyarColors.onDarkMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    final normalizedStatus = status.trim().toLowerCase();

    Color badgeColor;
    switch (normalizedStatus) {
      case 'active':
        badgeColor = NachiyarColors.success;
        break;
      case 'closed':
        badgeColor = NachiyarColors.magenta;
        break;
      default:
        badgeColor = NachiyarColors.inkMuted;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.8.w, vertical: 0.7.h),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      alignment: Alignment.center,
      child: Text(
        status,
        style: GoogleFonts.hindMadurai(
          fontSize: 12.sp,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailChip(String label, {int maxLines = 1}) {
    return Container(
      constraints: BoxConstraints(maxWidth: 45.w),
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.8.h),
      decoration: BoxDecoration(
        color: NachiyarColors.navyDeep.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: NachiyarColors.goldCard.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        maxLines: maxLines,
        label,
        style: GoogleFonts.hindMadurai(
          fontSize: 13.sp,
          color: NachiyarColors.goldCard,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
