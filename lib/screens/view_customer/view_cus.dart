import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/provider/list_provider.dart';
import 'package:customer_gold_app/screens/view_customer/full_view_cus.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class CustomerListScreen extends HookConsumerWidget {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loanListAsync = ref.watch(viewLoanProvider);
    final s = AppStrings(ref.watch(languageProvider));

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: NachiyarColors.paper,
        appBar: NachiyarTheme.appBar(
          title: s.customerLoans,
          titleFontSize: 16.5.sp,
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(child: LanguageTogglePill(compact: true)),
            ),
          ],
        ),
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

              return _buildLoanList(context, activeLoans, s);
            },
            error:
                (e, _) => Center(
                  child: Padding(
                    padding: EdgeInsets.all(4.w),
                    child: Text(
                      'Error: $e',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.error,
                        fontSize: 14.5.sp,
                      ),
                    ),
                  ),
                ),
            loading: () => const Center(child: NachiyarGoldLoader()),
          ),
        ),
      ),
    );
  }

  Widget _buildLoanList(BuildContext context, List loans, AppStrings s) {
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('animations/Empty.json', height: 25.h),
            SizedBox(height: 2.h),
            Text(
              s.noLoansFound,
              style: GoogleFonts.hindMadurai(
                fontSize: 15.sp,
                color: NachiyarColors.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 3.h),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        final branchLabel =
            loan.mfin == 'NACHIYAR GOLD FINANCE'
                ? 'Sankarankovil'
                : (loan.mfin ?? '');
        final interestLabel =
            '${double.tryParse(loan.inter)?.toStringAsFixed(2) ?? '0.00'} %';

        return GoldEntrance(
          delay: Duration(milliseconds: (index * 65).clamp(0, 260)),
          child: GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              var mfin = prefs.getString('Mfin');
              var pno = prefs.getString('Mobile');

              if (!context.mounted) return;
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
              margin: EdgeInsets.only(bottom: 2.2.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: NachiyarColors.gold, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: NachiyarColors.royalDeep.withValues(alpha: 0.24),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Top Radiant Gold Accent Line
                    Container(
                      height: 4.5,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: NachiyarGradients.goldHeader,
                      ),
                    ),

                    /// Main Royal Sapphire Body
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(
                            4.2.w,
                            1.8.h,
                            4.2.w,
                            1.8.h,
                          ),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                NachiyarColors.navyDeep,
                                NachiyarColors.navyMid,
                                NachiyarColors.royalDeep,
                                NachiyarColors.royalMid,
                              ],
                              stops: [0.0, 0.32, 0.72, 1.0],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// Top Row: Loan Number + Status Badge
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.loanNumber,
                                          style: GoogleFonts.hindMadurai(
                                            fontSize: 13.5.sp,
                                            color: NachiyarColors.onDarkMuted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 0.25.h),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '${loan.hpl ?? ''}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 17.5.sp,
                                              color: NachiyarColors.goldBright,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 2.5.w),
                                  _buildStatusBadge(
                                    loan.status ?? '',
                                    s.statusLabel(loan.status ?? ''),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.0.h),

                              /// Loan Type Chip (full width safe, zero overflow)
                              _buildLoanTypeChip(
                                '${s.loanType}: ${loan.color ?? 'N/A'}',
                              ),

                              SizedBox(height: 1.5.h),
                              const AnimatedGoldDivider(height: 1.2),
                              SizedBox(height: 1.5.h),

                              /// Amount & Interest Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.loanAmount,
                                          style: GoogleFonts.hindMadurai(
                                            fontSize: 13.5.sp,
                                            color: NachiyarColors.onDarkMuted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 0.25.h),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            '₹ ${loan.hpamount}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 20.sp,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.4.w,
                                      vertical: 0.85.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: NachiyarColors.navyDeep.withValues(
                                        alpha: 0.55,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: NachiyarColors.goldCard
                                            .withValues(alpha: 0.60),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          s.interestShort,
                                          style: GoogleFonts.hindMadurai(
                                            fontSize: 12.5.sp,
                                            color: NachiyarColors.onDarkMuted,
                                            fontWeight: FontWeight.w600,
                                            height: 1.1,
                                          ),
                                        ),
                                        SizedBox(height: 0.25.h),
                                        Text(
                                          interestLabel,
                                          style: GoogleFonts.poppins(
                                            fontSize: 15.5.sp,
                                            color: NachiyarColors.goldBright,
                                            fontWeight: FontWeight.w700,
                                            height: 1.15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Positioned.fill(
                          child: FloatingGoldParticles(
                            count: 8,
                            maxOpacity: 0.45,
                          ),
                        ),
                      ],
                    ),

                    /// Bottom Champagne-Gold Footer Strip (Branch Name + View Button)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.2.w,
                        vertical: 1.3.h,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFFFFDF4),
                            Color(0xFFFFF4D2),
                            NachiyarColors.goldCream,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        border: Border(
                          top: BorderSide(
                            color: NachiyarColors.gold,
                            width: 1.2,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              gradient: NachiyarGradients.royalHero,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: NachiyarColors.goldBright,
                              size: 17,
                            ),
                          ),
                          SizedBox(width: 2.5.w),
                          Expanded(
                            child: Text(
                              '${s.branchName} : $branchLabel',
                              softWrap: true,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hindMadurai(
                                fontSize: 14.sp,
                                color: NachiyarColors.royalDeep,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 3.w,
                              vertical: 0.65.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: NachiyarGradients.royalHero,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: NachiyarColors.gold,
                                width: 1.1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: NachiyarColors.royalDeep.withValues(
                                    alpha: 0.22,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.view,
                                  style: GoogleFonts.hindMadurai(
                                    fontSize: 13.sp,
                                    color: NachiyarColors.goldCard,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                                SizedBox(width: 0.8.w),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: NachiyarColors.goldBright,
                                  size: 12,
                                ),
                              ],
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

  Widget _buildStatusBadge(String rawStatus, String displayStatus) {
    final normalizedStatus = rawStatus.trim().toLowerCase();

    Color badgeColor;
    Color dotColor;
    switch (normalizedStatus) {
      case 'active':
        badgeColor = NachiyarColors.success;
        dotColor = const Color(0xFF86EFAC);
        break;
      case 'closed':
        badgeColor = NachiyarColors.magenta;
        dotColor = NachiyarColors.magentaSoft;
        break;
      default:
        badgeColor = NachiyarColors.inkMuted;
        dotColor = Colors.white70;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.2.w, vertical: 0.65.h),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 1.5.w),
          Text(
            displayStatus,
            style: GoogleFonts.hindMadurai(
              fontSize: 13.5.sp,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanTypeChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.45.h),
      decoration: BoxDecoration(
        color: NachiyarColors.gold.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: NachiyarColors.goldCard.withValues(alpha: 0.55),
        ),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.hindMadurai(
          fontSize: 13.5.sp,
          color: NachiyarColors.goldCard,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}
