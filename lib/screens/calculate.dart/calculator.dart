import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

class GoldLoanCalculatorScreen extends HookConsumerWidget {
  const GoldLoanCalculatorScreen({super.key});

  String _formatWeight(double val) {
    if (val == val.roundToDouble()) {
      return val.toInt().toString();
    }
    return val.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _formatInr(double val) {
    final formatter = NumberFormat('#,##,###', 'en_IN');
    return formatter.format(val.round());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings(ref.watch(languageProvider));
    final dashModel = ref.watch(dashProvider);
    final api916Rate =
        double.tryParse(
          dashModel?.customer?.goldRate?.gdays?.toString() ?? '0',
        ) ??
        0.0;

    final rateController = useTextEditingController(
      text: api916Rate > 0 ? api916Rate.toStringAsFixed(0) : '',
    );
    final grossController = useTextEditingController();
    final deductionController = useTextEditingController();

    final enteredRate = useState<double>(api916Rate > 0 ? api916Rate : 0.0);
    final grossWeight = useState<double>(0.0);
    final deductionWeight = useState<double>(0.0);
    final netWeight = useState<double>(0.0);
    final eligibleLoan = useState<double>(0.0);
    final hasCalculated = useState<bool>(false);

    void calculateEligibleLoan() {
      FocusScope.of(context).unfocus();
      final rate = double.tryParse(rateController.text.trim()) ?? 0.0;
      final gross = double.tryParse(grossController.text.trim()) ?? 0.0;
      final deduction = double.tryParse(deductionController.text.trim()) ?? 0.0;

      if (rate <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.invalidRateError,
              style: GoogleFonts.hindMadurai(),
            ),
            backgroundColor: NachiyarColors.error,
          ),
        );
        return;
      }

      if (gross <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.invalidGrossError,
              style: GoogleFonts.hindMadurai(),
            ),
            backgroundColor: NachiyarColors.error,
          ),
        );
        return;
      }

      if (deduction < 0 || deduction >= gross) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              s.invalidDeductionError,
              style: GoogleFonts.hindMadurai(),
            ),
            backgroundColor: NachiyarColors.error,
          ),
        );
        return;
      }

      final net = gross - deduction;
      enteredRate.value = rate;
      grossWeight.value = gross;
      deductionWeight.value = deduction;
      netWeight.value = net;
      eligibleLoan.value = net * rate;
      hasCalculated.value = true;
    }

    Widget buildRateHeroCard() {
      return Stack(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.3.h),
            decoration: BoxDecoration(
              gradient: NachiyarGradients.royalHero,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NachiyarColors.gold, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: NachiyarColors.royalDeep.withValues(alpha: 0.24),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: NachiyarGradients.goldPanel,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NachiyarColors.goldDeep,
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: NachiyarColors.ink,
                    size: 24,
                  ),
                ),
                SizedBox(width: 3.2.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          s.goldLoanEstimator,
                          maxLines: 1,
                          style: GoogleFonts.marcellus(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: NachiyarColors.goldCard,
                          ),
                        ),
                      ),
                      SizedBox(height: 0.45.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.6.w,
                            vertical: 0.25.h,
                          ),
                          decoration: BoxDecoration(
                            color: NachiyarColors.navyDeep.withValues(
                              alpha: 0.48,
                            ),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: NachiyarColors.goldBright.withValues(
                                alpha: 0.65,
                              ),
                            ),
                          ),
                          child: Text(
                            s.purity916Only,
                            maxLines: 1,
                            style: GoogleFonts.hindMadurai(
                              color: NachiyarColors.goldBright,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              child: FloatingGoldParticles(count: 10, maxOpacity: 0.50),
            ),
          ),
        ],
      );
    }

    Widget buildInputField({
      required TextEditingController controller,
      required String label,
      required String hint,
      required String suffixText,
      required IconData icon,
      required Color iconBg,
      required Color iconBorder,
      required Color iconColor,
    }) {
      return TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
        ],
        style: GoogleFonts.poppins(
          color: NachiyarColors.ink,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: GoogleFonts.hindMadurai(
            color: NachiyarColors.goldText,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w700,
          ),
          hintStyle: GoogleFonts.hindMadurai(
            color: NachiyarColors.inkMuted.withValues(alpha: 0.7),
            fontSize: 13.sp,
          ),
          suffixText: suffixText,
          suffixStyle: GoogleFonts.poppins(
            color: NachiyarColors.royalDeep,
            fontWeight: FontWeight.w700,
            fontSize: 13.sp,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 10, right: 8),
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: iconBorder),
              ),
              child: Icon(icon, color: iconColor, size: 16.5.sp),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 52,
            minHeight: 36,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: NachiyarColors.goldBorder,
              width: 1.2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: NachiyarColors.royalMid,
              width: 1.8,
            ),
          ),
          filled: true,
          fillColor: NachiyarColors.paper,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            vertical: 1.3.h,
            horizontal: 3.w,
          ),
        ),
        onChanged: (_) {
          if (hasCalculated.value) {
            hasCalculated.value = false;
          }
        },
      );
    }

    Widget buildCalculatorForm() {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.5.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: NachiyarColors.goldBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: NachiyarColors.royalDeep.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 2.0.h,
                        decoration: BoxDecoration(
                          gradient: NachiyarGradients.magentaAccent,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          s.goldWeightRateDetails,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.marcellus(
                            color: NachiyarColors.royalDeep,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 2.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.6.w,
                    vertical: 0.3.h,
                  ),
                  decoration: BoxDecoration(
                    color: NachiyarColors.cream,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: NachiyarColors.gold),
                  ),
                  child: Text(
                    '22K (916)',
                    style: GoogleFonts.poppins(
                      color: NachiyarColors.goldInk,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.3.h),
            buildInputField(
              controller: rateController,
              label: s.goldRate916Input,
              hint: s.goldRateHint,
              suffixText: '/${s.gramUnit}',
              icon: Icons.currency_rupee_rounded,
              iconBg: NachiyarColors.cream,
              iconBorder: NachiyarColors.goldBorder,
              iconColor: NachiyarColors.goldText,
            ),
            SizedBox(height: 1.2.h),
            buildInputField(
              controller: grossController,
              label: s.grossWeightInput,
              hint: s.grossWeightHint,
              suffixText: s.gramUnit,
              icon: Icons.scale_rounded,
              iconBg: const Color(0xFFEFF6FF),
              iconBorder: const Color(0xFFBFDBFE),
              iconColor: NachiyarColors.royalMid,
            ),
            SizedBox(height: 1.2.h),
            buildInputField(
              controller: deductionController,
              label: s.deductionInput,
              hint: s.deductionHint,
              suffixText: s.gramUnit,
              icon: Icons.remove_circle_outline_rounded,
              iconBg: NachiyarColors.magentaTint,
              iconBorder: NachiyarColors.magentaLine,
              iconColor: NachiyarColors.magenta,
            ),
          ],
        ),
      );
    }

    Widget buildCalculateButton() {
      return SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: calculateEligibleLoan,
          child: GoldShimmerSweep(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 1.45.h),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: NachiyarGradients.goldButton,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: NachiyarColors.goldDeep, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: NachiyarColors.gold.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.calculate_rounded,
                        color: NachiyarColors.ink,
                        size: 20,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        s.calculateEligibleLoan,
                        style: GoogleFonts.hindMadurai(
                          color: NachiyarColors.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5.sp,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget buildSummaryRow(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 0.32.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.hindMadurai(
                  color: NachiyarColors.goldInk,
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: NachiyarColors.ink,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildResultsCard() {
      return GoldShimmerSweep(
        duration: const Duration(milliseconds: 3200),
        borderRadius: BorderRadius.circular(18),
        opacity: 0.28,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.35.h),
          decoration: BoxDecoration(
            gradient: NachiyarGradients.goldPanel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: NachiyarColors.goldDeep, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.goldDeep.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildSummaryRow(
                s.grossWeight,
                '${_formatWeight(grossWeight.value)} ${s.gramUnit}',
              ),
              buildSummaryRow(
                s.stoneEnamelDeduction,
                '- ${_formatWeight(deductionWeight.value)} ${s.gramUnit}',
              ),
              buildSummaryRow(
                s.netGoldWeight,
                '${_formatWeight(netWeight.value)} ${s.gramUnit}',
              ),
              Divider(
                color: NachiyarColors.goldDeep.withValues(alpha: 0.40),
                height: 1.4.h,
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 3.5.w,
                  vertical: 1.0.h,
                ),
                decoration: BoxDecoration(
                  gradient: NachiyarGradients.royalHero,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NachiyarColors.gold, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              s.eligibleLoan,
                              maxLines: 1,
                              style: GoogleFonts.marcellus(
                                color: NachiyarColors.goldCard,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            enteredRate.value > 0
                                ? '₹${_formatInr(enteredRate.value)} / ${s.perGram}'
                                : s.netWeightXRate,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hindMadurai(
                              color: NachiyarColors.onDarkMuted,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      flex: 4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          netWeight.value > 0
                              ? '₹ ${_formatInr(eligibleLoan.value)}'
                              : '₹ 0',
                          style: GoogleFonts.poppins(
                            color: NachiyarColors.goldBright,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: NachiyarColors.paper,
        appBar: NachiyarTheme.appBar(
          title: s.goldLoanCalculator,
          centerTitle: true,
          titleFontSize: 15.5.sp,
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 3.w),
              child: const Center(child: LanguageTogglePill(compact: true)),
            ),
          ],
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: NachiyarGradients.pageBackground,
          ),
          padding: EdgeInsets.fromLTRB(4.w, 1.5.h, 4.w, 1.5.h),
          child: Column(
            children: [
              GoldEntrance(
                delay: const Duration(milliseconds: 50),
                child: buildRateHeroCard(),
              ),
              SizedBox(height: 1.4.h),
              GoldEntrance(
                delay: const Duration(milliseconds: 110),
                child: buildCalculatorForm(),
              ),
              SizedBox(height: 1.4.h),
              GoldEntrance(
                delay: const Duration(milliseconds: 170),
                child: buildCalculateButton(),
              ),
              SizedBox(height: 1.4.h),
              GoldEntrance(
                delay: const Duration(milliseconds: 230),
                child: buildResultsCard(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
