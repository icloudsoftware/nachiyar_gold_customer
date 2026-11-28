import 'package:customer_gold_app/screens/view_customer/full_view_cus.dart';
import 'package:customer_gold_app/provider/list_provider.dart';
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
    final Color darkBackground = Colors.white;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: darkBackground,
        appBar: AppBar(
          backgroundColor: Color(0xFF3338A0),
          title: Text(
            'Customer Loans',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          // bottom: TabBar(
          //   unselectedLabelColor: Colors.grey,
          //   labelColor: Colors.white,
          //   indicatorColor: Colors.white,
          //   labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          //   tabs: const [
          //     Tab(text: 'All'),
          //     Tab(text: 'Active',),
          //     Tab(text: 'Closed'),
          //   ],
          // ),
        ),

        body: loanListAsync.when(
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
                  style: GoogleFonts.poppins(
                    color: Colors.redAccent,
                    fontSize: 14.sp,
                  ),
                ),
              ),
          loading:
              () => Center(
                child: Lottie.asset('animations/goldcoin.json', height: 20.h),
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

        return GestureDetector(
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
            margin: EdgeInsets.only(bottom: 3.w),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF0F2A44).withOpacity(0.7),
                  const Color(0xFF1CB5E0),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildDetailChip('Loan Number:\n${loan.hpl}', maxLines: 2),
                    SizedBox(width: 2.w),
                    _buildDetailChip('Loan Type: ${loan.color ?? 'N/A'}'),
                    const Spacer(),
                    _buildStatusBadge(loan.status ?? ''),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Loan Amount : ₹ ${loan.hpamount}',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Int : ${double.tryParse(loan.inter)?.toStringAsFixed(2) ?? '0.00'} %',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Text(
                  'Branch Name : ${loan.mfin == 'NACHIYAR GOLD FINANCE' ? 'Sankarankovil' : loan.mfin}',
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
        badgeColor = Colors.green;
        break;
      case 'closed':
        badgeColor = Colors.red;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      width: 15.w,
      height: 7.w,
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: Text(
        status,
        style: GoogleFonts.poppins(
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
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: const Color(0xFF333333).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        maxLines: maxLines,
        label,
        style: GoogleFonts.poppins(fontSize: 13.sp, color: Colors.white),
      ),
    );
  }
}
