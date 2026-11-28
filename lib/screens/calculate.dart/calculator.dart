import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sizer/sizer.dart';

class GoldLoanCalculatorScreen extends HookConsumerWidget {
  const GoldLoanCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Colors
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color darkBackground = const Color(0xFF121212);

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
      return Column(
        children: [
          Text(
            karat,
            style: GoogleFonts.poppins(
              color: Colors.grey[400],
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            rate,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    Widget buildGoldRatesCard() {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2A44).withOpacity(0.7), Color(0xFF1CB5E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryGold.withOpacity(0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryGold,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: goldRates.entries
                    .map(
                      (entry) => _buildRateItem(
                    entry.key,
                    '₹${entry.value.toStringAsFixed(0)}/g',
                  ),
                ).toList(),
              ),
              SizedBox(height: 1.h),
              Divider(color: Colors.grey[700]),
              SizedBox(height: 1.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Interest Rate',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Colors.grey[400],
                    ),
                  ),
                  Text(
                    '$interestRate% per annum',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

    }

    Widget buildResultRow(String label, String value, {bool isTotal = false}) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                color: isTotal ? primaryGold : Colors.grey[400],
                fontSize: isTotal ? 16.sp : 14.sp,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: isTotal ? primaryGold : Colors.white,
                fontSize: isTotal ? 18.sp : 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildResultsCard() {
      return Card(
        color: Colors.grey[900],
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: primaryGold.withOpacity(0.3)),
        ),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              Text(
                'Loan Calculation Results',
                style: GoogleFonts.poppins(
                  color: primaryGold,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 3.h),
              buildResultRow('Gold Value',
                  '₹${(goldWeight.value * goldRates[selectedKarat.value]!).toStringAsFixed(2)}'),
              buildResultRow('Loan Amount (75%)', '₹${loanAmount.value.toStringAsFixed(2)}'),
              buildResultRow('Interest (${selectedDuration.value} months)',
                  '₹${interestAmount.value.toStringAsFixed(2)}'),
              Divider(color: Colors.grey[700], height: 3.h),
              buildResultRow('Total Payable', '₹${totalDues.value.toStringAsFixed(2)}',
                  isTotal: true),
            ],
          ),
        ),
      );
    }

    Widget buildCalculatorForm() {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2A44).withOpacity(0.7), Color(0xFF1CB5E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryGold.withOpacity(0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
                  labelStyle: GoogleFonts.poppins(color: primaryGold,fontWeight: FontWeight.bold,fontSize: 18.sp),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold.withOpacity(0.5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold, width: 1.5),
                  ),
                  filled: true,
                  fillColor: Colors.grey[800],
                ),
                dropdownColor: Colors.grey[800],
                items: goldRates.keys.map((String karat) {
                  return DropdownMenuItem<String>(
                    value: karat,
                    child: Text(
                      karat,
                      style: GoogleFonts.poppins(color: Colors.grey[400]),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedKarat.value = value!;
                  showResults.value = false;
                },
              ),

              SizedBox(height: 3.h),

              TextFormField(
                keyboardType: TextInputType.number,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Gold Weight (grams)',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold.withOpacity(0.5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold, width: 1.5),
                  ),
                  filled: true,
                  fillColor: Colors.grey[800],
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
          gradient: LinearGradient(
            colors: [Color(0xFF0F2A44).withOpacity(0.7), Color(0xFF1CB5E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryGold.withOpacity(0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.grey[400],
                ),
              ),

              SizedBox(height: 1.h),

              DropdownButtonFormField<int>(
                value: selectedDuration.value,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: primaryGold),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: primaryGold.withOpacity(0.5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: primaryGold,
                      width: 1.5,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey[800],
                ),
                dropdownColor: Colors.grey[800],
                items: durationOptions.map((int months) {
                  return DropdownMenuItem<int>(
                    value: months,
                    child: Text(
                      '$months months',
                      style: GoogleFonts.poppins(color: Colors.white),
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
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF3338A0).withOpacity(0.2),
            padding: EdgeInsets.symmetric(vertical: 1.5.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            if (goldWeight.value <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Please enter valid gold weight',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            // Calculate loan
            loanAmount.value =
                (goldWeight.value * (goldRates[selectedKarat.value] ?? 0)) * 0.75;


            double years = selectedDuration.value / 12;
            interestAmount.value = loanAmount.value * (interestRate / 100) * years;

            totalDues.value = loanAmount.value + interestAmount.value;
            showResults.value = true;
          },
          child: Text(
            'CALCULATE LOAN',
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFF3338A0),
        centerTitle: true,
        title: Text(
          'Gold Loan Calculator',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16.sp,
          ),
   
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            buildGoldRatesCard(),
            SizedBox(height: 3.h),
            buildCalculatorForm(),
            SizedBox(height: 3.h),
            buildDurationDropdown(),
            SizedBox(height: 5.h),
            buildCalculateButton(),
            SizedBox(height: 3.h),
            if (showResults.value) buildResultsCard(),
          ],
        ),
      ),
    );
  }
}
