import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sizer/sizer.dart';

class GoldLoanCalculatorScreen extends HookConsumerWidget {
  const GoldLoanCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goldWeight = useState<double>(0.0);
    final selectedKarat = useState<String>('22K (916)');
    final selectedDuration = useState<int>(1);
    final loanAmount = useState<double>(0.0);
    final interestAmount = useState<double>(0.0);
    final totalDues = useState<double>(0.0);
    final showResults = useState<bool>(false);
    final dashModel = ref.watch(dashProvider);
    final customer = dashModel?.customer;

    final double gold916Rate =
        double.tryParse(customer?.goldRate?.gdays?.toString() ?? '0') ?? 0.0;
    final double gold20Rate =
        double.tryParse(customer?.goldRate?.gdays1?.toString() ?? '0') ?? 0.0;

    final double gold18Rate =
        double.tryParse(customer?.goldRate?.gdays2?.toString() ?? '0') ?? 0.0;
    // Constants
    final Map<String, double> goldRates = {
      '22K (916)': gold916Rate,
      '20K (ordinary)': gold20Rate,
      '18K': gold18Rate,
    };

    const double interestRate = 12.0;
    final List<int> durationOptions = [ 1,3,6,12];



    Widget _buildRateItem(String karat, String rate) {
      return Expanded(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.5.w),
          decoration: BoxDecoration(
            color: NachiyarColors.navyDeep.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: NachiyarColors.goldCard.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: [
              Text(
                karat,
                textAlign: TextAlign.center,
                style: GoogleFonts.hindMadurai(
                  color: NachiyarColors.goldCard,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.4.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rate,
                  style: GoogleFonts.hindMadurai(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildGoldRatesCard() {
      return Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: NachiyarGradients.royalHero,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NachiyarColors.gold, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: NachiyarColors.royalDeep.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Today's Gold Rates",
                    style: GoogleFonts.marcellus(
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.bold,
                      color: NachiyarColors.goldCard,
                    ),
                  ),
                  SizedBox(height: 1.8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children:
                        goldRates.entries
                            .map(
                              (entry) => _buildRateItem(
                                entry.key,
                                '₹${entry.value.toStringAsFixed(0)}/g',
                              ),
                            )
                            .toList(),
                  ),
                  SizedBox(height: 1.4.h),
                  const AnimatedGoldDivider(height: 1.1),
                  SizedBox(height: 0.8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Interest Rate',
                        style: GoogleFonts.hindMadurai(
                          fontSize: 14.sp,
                          color: NachiyarColors.onDarkMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '$interestRate% per annum',
                        style: GoogleFonts.hindMadurai(
                          fontSize: 14.5.sp,
                          color: NachiyarColors.goldCard,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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

    Widget buildResultRow(String label, String value, {bool isTotal = false}) {
      if (isTotal) {
        return Container(
          margin: EdgeInsets.only(top: 0.8.h),
          padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.3.h),
          decoration: BoxDecoration(
            gradient: NachiyarGradients.royalHero,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NachiyarColors.gold),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.marcellus(
                  color: NachiyarColors.goldCard,
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.hindMadurai(
                  color: Colors.white,
                  fontSize: 17.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.symmetric(vertical: 0.9.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.hindMadurai(
                color: NachiyarColors.goldInk,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.hindMadurai(
                color: NachiyarColors.ink,
                fontSize: 14.5.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildResultsCard() {
      return GoldEntrance(
        child: GoldShimmerSweep(
          duration: const Duration(milliseconds: 3200),
          borderRadius: BorderRadius.circular(18),
          opacity: 0.30,
          child: Container(
            decoration: BoxDecoration(
              gradient: NachiyarGradients.goldPanel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NachiyarColors.goldDeep, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: NachiyarColors.goldDeep.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                children: [
                  Text(
                    'Loan Calculation Results',
                    style: GoogleFonts.marcellus(
                      color: NachiyarColors.royalDeep,
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 1.8.h),
                  buildResultRow(
                    'Gold Value',
                    '₹${(goldWeight.value * goldRates[selectedKarat.value]!).toStringAsFixed(2)}',
                  ),
                  buildResultRow(
                    'Loan Amount (75%)',
                    '₹${loanAmount.value.toStringAsFixed(2)}',
                  ),
                  buildResultRow(
                    'Interest (${selectedDuration.value} months)',
                    '₹${interestAmount.value.toStringAsFixed(2)}',
                  ),
                  Divider(
                    color: NachiyarColors.goldDeep.withValues(alpha: 0.45),
                    height: 2.5.h,
                  ),
                  buildResultRow(
                    'Total Payable',
                    '₹${totalDues.value.toStringAsFixed(2)}',
                    isTotal: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget buildCalculatorForm() {
      return Container(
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
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: selectedKarat.value,
                decoration: InputDecoration(
                  labelText: 'Gold Purity',
                  labelStyle: GoogleFonts.hindMadurai(
                    color: NachiyarColors.goldText,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: NachiyarColors.goldBorder),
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
                ),
                dropdownColor: NachiyarColors.paper,
                iconEnabledColor: NachiyarColors.royalDeep,
                items: goldRates.keys.map((String karat) {
                  return DropdownMenuItem<String>(
                    value: karat,
                    child: Text(
                      karat,
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedKarat.value = value!;
                  showResults.value = false;
                },
              ),

              SizedBox(height: 2.5.h),

              TextFormField(
                keyboardType: TextInputType.number,
                style: GoogleFonts.hindMadurai(
                  color: NachiyarColors.ink,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  labelText: 'Gold Weight (grams)',
                  labelStyle: GoogleFonts.hindMadurai(
                    color: NachiyarColors.goldText,
                    fontWeight: FontWeight.w600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: NachiyarColors.goldBorder),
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
                ),
                onChanged: (value) {
                  goldWeight.value = double.tryParse(value) ?? 0.0;
                  showResults.value = false;
                },
              ),
            ],
          ),
        ),
      );
    }

    Widget buildDurationDropdown() {
      return Container(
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
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Loan Duration',
                style: GoogleFonts.hindMadurai(
                  fontSize: 14.sp,
                  color: NachiyarColors.goldText,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 1.h),

              DropdownButtonFormField<int>(
                value: selectedDuration.value,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: NachiyarColors.goldBorder),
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
                ),
                dropdownColor: NachiyarColors.paper,
                iconEnabledColor: NachiyarColors.royalDeep,
                items: durationOptions.map((int months) {
                  return DropdownMenuItem<int>(
                    value: months,
                    child: Text(
                      '$months months',
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedDuration.value = value!;
                  showResults.value = false;
                },
              ),
            ],
          ),
        ),
      );
    }

    Widget buildCalculateButton() {
      return SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: () {
            if (goldWeight.value <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Please enter valid gold weight',
                    style: GoogleFonts.hindMadurai(),
                  ),
                  backgroundColor: NachiyarColors.error,
                ),
              );
              return;
            }
            // Calculate loan
            loanAmount.value =
                (goldWeight.value * (goldRates[selectedKarat.value] ?? 0)) *
                0.75;

            double years = selectedDuration.value / 12;
            interestAmount.value =
                loanAmount.value * (interestRate / 100) * years;

            totalDues.value = loanAmount.value + interestAmount.value;
            showResults.value = true;
          },
          child: GoldShimmerSweep(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 1.7.h),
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
              child: Text(
                'CALCULATE LOAN',
                style: GoogleFonts.hindMadurai(
                  color: NachiyarColors.ink,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: NachiyarColors.paper,
      appBar: NachiyarTheme.appBar(
        title: 'Gold Loan Calculator',
        centerTitle: true,
        titleFontSize: 16.sp,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              buildGoldRatesCard(),
              SizedBox(height: 2.5.h),
              buildCalculatorForm(),
              SizedBox(height: 2.5.h),
              buildDurationDropdown(),
              SizedBox(height: 3.5.h),
              buildCalculateButton(),
              SizedBox(height: 3.h),
              if (showResults.value) buildResultsCard(),
            ],
          ),
        ),
      ),
    );
  }
}
