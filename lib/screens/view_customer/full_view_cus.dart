import 'dart:ui';
import 'package:bot_toast/bot_toast.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:customer_gold_app/helper/max_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sizer/sizer.dart';
import '../../Model/due_model.dart';
import '../../controller/dash_controller.dart';

class CustomerFullView extends HookConsumerWidget {
  final String? hpl;
  final String? mfin;
  final String? pno;

  CustomerFullView({this.hpl, this.mfin, this.pno});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Razorpay razorpay = Razorpay();
    var fullviewCntrlr = Get.put(FullViewController());

    /// ------------------ Razorpay handlers ------------------

    void _handlePaymentSuccess(PaymentSuccessResponse response) async {
      BotToast.showText(
        text: "Success ${response.paymentId}",
        contentColor: Colors.green.withOpacity(0.8),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void _handlePaymentError(PaymentFailureResponse response) {
      BotToast.showText(
        text: "Payment Process Cancelled",
        contentColor: Colors.red.withOpacity(0.8),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void _handleExternalWallet(ExternalWalletResponse response) {
      BotToast.showText(
        text: "Wallet: ${response.walletName}",
        contentColor: Colors.green.withOpacity(0.8),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void openCheckout(String? amount) {
      var options = {
        'key': ApiConstant.RAZORPAY_KEY_ID,
        'amount': amount,
        'name': 'Naachiyar Gold Finance',
        'description': 'Due Payment',
        'prefill': {'contact': '+919095909311', 'email': 'mpk9494@gmail.com'},
        'external': {
          'wallets': ['paytm', 'Gpay'],
        },
      };

      razorpay.open(options);
    }

    /// ------------------ Effects ------------------
    useEffect(() {
      razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

      fullviewCntrlr.LoanFullView(hpl: hpl, mfin: mfin, pno: pno);

      return null;
    }, []);
    // ONLY UI CHANGED — LOGIC SAME

    void showPaymentDialog({
      required BuildContext context,
      required String interestAmount,
      required String closureAmount,
    }) {
      final TextEditingController amountController = TextEditingController();
      String selectedType = "Interest Amount";
      final double maxInterest = double.tryParse(interestAmount) ?? 0;
      amountController.text = interestAmount;

      final List<String> paymentOptions = [
        "Interest Amount",
        "Loan Closure",
        "Partial Amount",
      ];

      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: "Payment",
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, _, __) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: Material(
                  color: Colors.black.withOpacity(0.4),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.88,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Loan Payment",
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.grey,
                                ),
                                onPressed: () => Navigator.pop(context),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // ✅ Radio Button Options (Column)
                          Column(
                            children:
                                paymentOptions.map((option) {
                                  String badgeText = '';
                                  if (option == "Interest Amount") {
                                    badgeText = "₹ $interestAmount";
                                  } else if (option == "Loan Closure") {
                                    badgeText = "₹ $closureAmount";
                                  } else if (option == "Partial Amount") {
                                    badgeText = "Max ₹ $interestAmount";
                                  }

                                  final isSelected = selectedType == option;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? const Color(0xFFFFF7ED)
                                              : Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? const Color(0xFFF59E0B)
                                                : Colors.grey.shade200,
                                        width: isSelected ? 1.5 : 1.0,
                                      ),
                                    ),
                                    child: RadioListTile<String>(
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              option,
                                              style: GoogleFonts.poppins(
                                                fontSize: 14.5.sp,
                                                fontWeight:
                                                    isSelected
                                                        ? FontWeight.w600
                                                        : FontWeight.w500,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            badgeText,
                                            style: GoogleFonts.poppins(
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  isSelected
                                                      ? const Color(0xFFD97706)
                                                      : Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      value: option,
                                      groupValue: selectedType,
                                      activeColor: const Color(0xFFF59E0B),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                      dense: true,
                                      onChanged: (String? value) {
                                        if (value != null) {
                                          setState(() {
                                            selectedType = value;
                                            if (value == "Interest Amount") {
                                              amountController.text =
                                                  interestAmount;
                                            } else if (value ==
                                                "Loan Closure") {
                                              amountController.text =
                                                  closureAmount;
                                            } else if (value ==
                                                "Partial Amount") {
                                              amountController.clear();
                                            }
                                          });
                                        }
                                      },
                                    ),
                                  );
                                }).toList(),
                          ),

                          const SizedBox(height: 12),

                          // ✅ Dynamic Input Field
                          TextField(
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            readOnly: selectedType != "Partial Amount",
                            inputFormatters:
                                selectedType == "Partial Amount"
                                    ? [
                                      FilteringTextInputFormatter.digitsOnly,
                                      MaxValueFormatter(maxInterest),
                                    ]
                                    : [FilteringTextInputFormatter.digitsOnly],
                            style: GoogleFonts.poppins(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            decoration: InputDecoration(
                              labelText:
                                  selectedType == "Partial Amount"
                                      ? "Enter Partial Amount"
                                      : selectedType,
                              labelStyle: GoogleFonts.poppins(
                                fontSize: 13.5.sp,
                                color: Colors.grey.shade700,
                              ),
                              hintText:
                                  selectedType == "Partial Amount"
                                      ? "Enter amount ≤ ₹$interestAmount"
                                      : null,
                              hintStyle: GoogleFonts.poppins(
                                fontSize: 13.5.sp,
                                color: Colors.grey.shade500,
                              ),
                              helperText:
                                  selectedType == "Partial Amount"
                                      ? "Payable within interest amount (₹$interestAmount)"
                                      : null,
                              helperStyle: GoogleFonts.poppins(
                                fontSize: 12.sp,
                                color: const Color(0xFFD97706),
                              ),
                              filled: true,
                              fillColor:
                                  selectedType == "Partial Amount"
                                      ? Colors.white
                                      : Colors.grey.shade100,
                              prefixIcon: const Icon(
                                Icons.currency_rupee,
                                color: Color(0xFF3338A0),
                                size: 21,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color:
                                      selectedType == "Partial Amount"
                                          ? const Color(0xFFF59E0B)
                                          : Colors.grey.shade300,
                                  width:
                                      selectedType == "Partial Amount"
                                          ? 1.5
                                          : 1.0,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF3338A0),
                                  width: 2.0,
                                ),
                              ),
                            ),
                          ),

                          // ℹ️ UPI Limit Notice (When amount > 1 Lakh or Loan Closure selected or closure amount > 1 Lakh)
                          if ((double.tryParse(amountController.text) ?? 0) >
                                  100000 ||
                              selectedType == "Loan Closure" ||
                              (double.tryParse(closureAmount) ?? 0) > 100000)
                            Container(
                              margin: const EdgeInsets.only(top: 14),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFDE68A),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: Color(0xFFD97706),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      "UPI-ல் ஒரு நாளைக்கு அதிகபட்சம் ₹1,00,000 மட்டுமே செலுத்த முடியும். பெரிய தொகைகளுக்கு Net Banking அல்லது Partial Payment-ஐப் பயன்படுத்தவும்.",
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.5.sp,
                                        color: const Color(0xFF92400E),
                                        fontWeight: FontWeight.w500,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 20),

                          // Action Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  "Cancel",
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey.shade600,
                                    fontSize: 14.5.sp,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF59E0B),
                                  elevation: 0,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                    vertical: 1.2.h,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  final enteredText =
                                      amountController.text.trim();
                                  final enteredAmount =
                                      double.tryParse(enteredText) ?? 0;

                                  if (enteredText.isEmpty ||
                                      enteredAmount <= 0) {
                                    BotToast.showText(
                                      text: "Please enter a valid amount",
                                      contentColor: Colors.red.withOpacity(0.8),
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.sp,
                                      ),
                                    );
                                    return;
                                  }

                                  if (selectedType == "Partial Amount" &&
                                      enteredAmount > maxInterest) {
                                    BotToast.showText(
                                      text:
                                          "Partial amount cannot exceed Interest Amount (₹$interestAmount)",
                                      contentColor: Colors.red.withOpacity(0.8),
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.sp,
                                      ),
                                    );
                                    return;
                                  }

                                  Navigator.pop(context);
                                  openCheckout(enteredText);
                                },
                                child: Text(
                                  "Pay Now",
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.5.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    final List<TransactionDummy> dummyTransactions = [
      TransactionDummy(
        date: "01-04-2026",
        receiptNo: "RCPT001",
        receiptDate: "01-04-2026",
        principal: "5000",
        interest: "500",
        fine: "50",
        total: "5550",
      ),
      TransactionDummy(
        date: "15-04-2026",
        receiptNo: "RCPT002",
        receiptDate: "15-04-2026",
        principal: "3000",
        interest: "300",
        fine: "0",
        total: "3300",
      ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        backgroundColor: const Color(0xFF3338A0),
        elevation: 0,
        title: Text(
          'Loan Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Obx(() {
        if (fullviewCntrlr.isLoading.value) {
          return Center(
            child: Lottie.asset('animations/goldcoin.json', height: 18.h),
          );
        }

        final details = fullviewCntrlr.loanViewDetails.first;
        final hp = num.tryParse(details.hpamount.toString()) ?? 0;
        final interest = num.tryParse(details.interest.toString()) ?? 0;
        DateTime loanDate = DateFormat(
          'dd-MM-yyyy',
        ).parse(details.hpdate ?? '');

        int monthsToAdd = int.tryParse(details.mschEdate.toString()) ?? 0;

        DateTime tempDate = DateTime(
          loanDate.year,
          loanDate.month + monthsToAdd + 1,
          0,
        );

        String renewalDate = DateFormat('dd-MM-yyyy').format(tempDate);
        return SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Loan Amount",
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13.sp,
                      ),
                    ),

                    SizedBox(height: 1.h),

                    Text(
                      "₹ ${details.hpamount}",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 2.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _miniItem("Loan No", details.hpl ?? ''),
                        _miniItem("Status", details.status ?? ''),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              /// 👤 CUSTOMER INFO
              _sectionTitle("Customer Info"),

              _infoCard([_row("Name", details.name ?? '')]),

              SizedBox(height: 2.h),

              /// 📄 LOAN DETAILS
              _sectionTitle("Loan Info"),

              _infoCard([
                // _row("Loan No", details.hpl ?? ''),
                _row("Loan Date", details.hpdate ?? ''),
                _row("Loan Renewal Date", renewalDate),
                _row("Loan Amount", "₹ ${details.hpamount}"),
                _row(
                  "Interest",
                  "${((double.tryParse(details.inter.toString()) ?? 0) * 12).toStringAsFixed(0)} %",
                ),
                _row("Valid Period", '${details.mschEdate} Months'),
                _row(
                  "Interest after Validity",
                  "${((double.tryParse(details.mschInter2.toString()) ?? 0) * 12).toStringAsFixed(0)}%",
                ),
                _row("Principal amount", "₹${details.hpamount ?? ''}"),
                _row(
                  "Remaining Principal Balance",
                  '₹ ${details.hpamount ?? ''}',
                ),
                _row("Interest amount / Month", "₹ ${details.interest ?? ''}"),
                _row(
                  "Interest amount / day",
                  "₹ ${((double.tryParse(details.interest.toString()) ?? 0) / 30).toStringAsFixed(0)}",
                ),

                _row(
                  "Remaining Interest Balance",
                  '₹ ${details.interest ?? ''}',
                  isHighlight: true,
                ),
                _row(
                  "Loan Closure",
                  (hp + interest) > 0 ? "₹ ${hp + interest}" : "₹ 0",
                  isHighlight: true,
                ),
                _row("Scheme Name", details.mschName ?? ''),
                _row(
                  "Branch Name",
                  details.mfin == "NACHIYAR GOLD FINANCE"
                      ? "Sankarankovil"
                      : (details.mfin ?? ''),
                ),
              ]),
              SizedBox(height: 2.h),
              _sectionTitle("Attachments"),
              Row(
                children: [
                  _imageCard(details.uimg),
                  SizedBox(width: 3.w),
                  _imageCard(details.img2),
                ],
              ),

              // /// 💳 PAYMENT MODE (HIDDEN FOR NOW)
              // SizedBox(height: 2.h),
              Obx(() {
                if (fullviewCntrlr.isLoading.value ||
                    fullviewCntrlr.loanViewDetails.isEmpty) {
                  return const SizedBox();
                }

                final details = fullviewCntrlr.loanViewDetails.first;
                final hp = num.tryParse(details.hpamount.toString()) ?? 0;
                final interest = num.tryParse(details.interest.toString()) ?? 0;
                final closureAmount = (hp + interest) > 0 ? (hp + interest) : 0;

                String formatAmount(num val) {
                  if (val % 1 == 0) return val.toInt().toString();
                  return val.toStringAsFixed(2);
                }

                return Container(
                  padding: EdgeInsets.fromLTRB(0, 2.h, 0, 1.h),
                  child: GestureDetector(
                    onTap:
                        details.status == 'Closed'
                            ? null
                            : () => showPaymentDialog(
                              context: context,
                              interestAmount: formatAmount(interest),
                              closureAmount: formatAmount(closureAmount),
                            ),
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color:
                            details.status == 'Closed'
                                ? Colors.grey
                                : const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          details.status == 'Closed' ? "Closed" : "Pay Now",
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              SizedBox(height: 3.h),

              /// 🧾 BILL DETAILS / TRANSACTION SUMMARY
              /// 🧾 BILL DETAILS / TRANSACTION SUMMARY
              /// 🧾 BILL DETAILS / TRANSACTION SUMMARY
              /// 🧾 TRANSACTION SUMMARY (API Connected)
              _sectionTitle("Transaction Summary"),

              Container(
                height: 25.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    /// HEADER with Download button
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 1.h,
                        horizontal: 2.w,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: _tableHeader("Date")),
                          Expanded(flex: 2, child: _tableHeader("Rcpt No")),
                          Expanded(flex: 2, child: _tableHeader("Prin")),
                          Expanded(flex: 2, child: _tableHeader("Int")),
                          Expanded(flex: 2, child: _tableHeader("Fine")),
                          Expanded(flex: 2, child: _tableHeader("Total")),
                          // Download button
                          Expanded(
                            flex: 1,
                            child: GestureDetector(
                              onTap: () async {
                                await _generateAndDownloadPDF(
                                  context,
                                  fullviewCntrlr.dueListDetails
                                      as List<
                                        TransactionDummy
                                      >, // 👈 API List pass செய்யப்படுகிறது
                                );
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 1.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.download,
                                        color: Colors.black,
                                        size: 14.sp,
                                      ),
                                      SizedBox(width: 0.5.w),
                                      Text(
                                        'PDF',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// API SCROLLABLE LIST
                    Expanded(
                      child:
                          fullviewCntrlr.dueListDetails.isEmpty
                              ? Center(
                                child: Text(
                                  "No Transactions Found",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              )
                              : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: fullviewCntrlr.dueListDetails.length,
                                itemBuilder: (context, index) {
                                  final e =
                                      fullviewCntrlr.dueListDetails[index];
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 1.5.h,
                                      horizontal: 2.w,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.paydate ?? ''),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.rno ?? ''),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.pri ?? '0'),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.rno ?? '0'),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.fine ?? '0'),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: _tableCell(e.amt ?? '0'),
                                        ),
                                        Expanded(flex: 1, child: Container()),
                                      ],
                                    ),
                                  );
                                },
                              ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 3.h),

              /// 📊 DUE HISTORY
              _sectionTitle("Due History"),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children:
                      fullviewCntrlr.dueListDetails.map((e) {
                        return Container(
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey.shade200),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                e.paydate ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF334155),
                                ),
                              ),
                              Text(
                                "₹${e.amt}",
                                style: const TextStyle(
                                  color: Color(0xFFD97706),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),
              ),

              SizedBox(height: 4.h),

              /// 💰 PAY BUTTON
            ],
          ),
        );
      }),
      // bottomNavigationBar: Obx(() {
      //   if (fullviewCntrlr.isLoading.value ||
      //       fullviewCntrlr.loanViewDetails.isEmpty) {
      //     return const SizedBox();
      //   }

      //   final details = fullviewCntrlr.loanViewDetails.first;

      //   return Container(
      //     padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 2.h),
      //     decoration: const BoxDecoration(
      //       color: Color(0xFF0F172A),
      //     ),
      //     child: GestureDetector(
      //       onTap: details.status == 'Closed'
      //           ? null
      //           : () => openCheckout(details.dueamt ?? '0'),
      //       child: Container(
      //         height: 6.h,
      //         decoration: BoxDecoration(
      //           color: details.status == 'Closed'
      //               ? Colors.grey
      //               : const Color(0xFFF59E0B),
      //           borderRadius: BorderRadius.circular(12),
      //         ),
      //         child: Center(
      //           child: Text(
      //             details.status == 'Closed' ? "Closed" : "Pay Now",
      //             style: GoogleFonts.poppins(
      //               color: Colors.black,
      //               fontWeight: FontWeight.bold,
      //               fontSize: 15.sp,
      //             ),
      //           ),
      //         ),
      //       ),
      //     ),
      //   );
      // }),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: const Color(0xFF1E293B),
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _tableHeader(String text) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: const Color(0xFF334155),
          fontWeight: FontWeight.bold,
          fontSize: 15.sp,
        ),
      ),
    );
  }

  Widget _tableCell(String text) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: const Color(0xFF0F172A), fontSize: 12.5.sp),
      ),
    );
  }

  Widget _row(
    String title,
    String value, {
    bool isLast = false,
    bool isHighlight = false,
  }) {
    return Container(
      margin: isHighlight ? EdgeInsets.symmetric(vertical: 0.5.h) : null,
      padding: EdgeInsets.symmetric(
        vertical: 1.2.h,
        horizontal: isHighlight ? 3.w : 0,
      ),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFFF97316) : null,
        borderRadius: isHighlight ? BorderRadius.circular(10) : null,
        border:
            isLast || isHighlight
                ? null
                : Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isHighlight ? Colors.white : Colors.grey.shade600,
              fontSize: 14.sp,
              fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isHighlight ? Colors.white : const Color(0xFF0F172A),
                fontSize: 14.sp,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: Colors.white70, fontSize: 12.sp)),
        Text(
          value,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _imageCard(String? img) {
    return Expanded(
      child: Container(
        height: 14.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade200,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            'https://darsana.ifon.in/user/$img',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.image, color: Colors.grey);
            },
          ),
        ),
      ),
    );
  }

  /// ------------------ Widgets ------------------
  Widget buildCustomerLoanCard({
    required WidgetRef ref,
    required String firstName,
    required String fatherName,
    required String address,
    required String phoneNumber,
    required String LoanNumber,
    required String loanAmount,
    required String totalGram,
    required String customerImagePath,
    required String jewelryImagePath,
    dynamic netWeight,
    dynamic stoneWeignt,
  }) {
    final dashModel = ref.watch(dashProvider);
    final customer = dashModel?.customer;
    print("dashModel $dashModel");
    print("customer ${customer}");
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.amber.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Customer Details:',
                style: GoogleFonts.poppins(
                  color: Colors.amber,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.h),
              _buildDetailRow('Name', firstName),
              _buildDetailRow('Customer Id ', LoanNumber),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.amber.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Loan Details:',
                style: GoogleFonts.poppins(
                  color: Colors.amber,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.h),
              _buildDetailRow('Loan Number', LoanNumber),
              _buildDetailRow('Loan Amount', loanAmount),
              _buildDetailRow('Loan Date', ""),
              _buildDetailRow('Loan Renewal Date', ""),
              _buildDetailRow('Principal Amount', ""),
              _buildDetailRow('Interest Amount', ""),
              _buildDetailRow('Interest Amount (Month)', ""),
              _buildDetailRow('Interest Amount (Day)', ""),
              _buildDetailRow('Interest Amount (Day)', ""),
              _buildDetailRow('Pending Interest', ""),
              SizedBox(height: 2.h),
              Row(
                children: [
                  _buildImageBox('Customer Photo', customerImagePath),
                  SizedBox(width: 4.w),
                  _buildImageBox('Jewelry Photo', jewelryImagePath),
                ],
              ),
              SizedBox(height: 2.h),
              _buildweight('Scheme Name:', '${customer?.details ?? ""}'),
              _buildweight('Branch Name:', ''),
              // _buildweight(
              //   'Net weight ',
              //   '₹ ${customer?.totalGoldNetweight ?? 0.0}',
              // ),
              // _buildweight(
              //   'Stone Weight',
              //   '₹ ${customer?.totalGoldStoneweight ?? 0.0}',
              // ),
              // _buildDetailRow('Loan Amount', '₹ $loanAmount'),
              // _buildDetailRow('Total Gram', '$totalGram g'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.7.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              maxLines: 4,
              label,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 13.sp,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildweight(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.7.h),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 13.sp,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageBox(String label, String imagePath) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12.sp),
          ),
          SizedBox(height: 1.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              imagePath,
              fit: BoxFit.cover,
              height: 13.h,
              width: double.infinity,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value:
                        loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                            : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.image, size: 18.h, color: Colors.grey);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanHistorySection({required List<DueList> dues}) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Due History',
            style: GoogleFonts.poppins(
              color: Colors.amber,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          _buildTableHeader(),

          /// ✅ Correct row mapping
          ...List.generate(
            dues.length,
            (index) => _buildTableRow(
              rct: dues[index].hpl ?? '',
              date: dues[index].paydate ?? '',
              total: dues[index].amt ?? '',
              principal: dues[index].pri ?? '',
              inst: dues[index].rno ?? '',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateAndDownloadPDF(
    BuildContext context,
    List<TransactionDummy> transactions,
    // Map<String, dynamic> loanDetails,
  ) async {
    try {
      // Create PDF document
      final pdf = pw.Document();

      // Add page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Center(
                  child: pw.Text(
                    'Transaction Summary',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                // Transaction Table
                pw.Table(
                  border: pw.TableBorder.all(),
                  columnWidths: {
                    0: pw.FlexColumnWidth(1.5),
                    1: pw.FlexColumnWidth(1.5),
                    2: pw.FlexColumnWidth(1.5),
                    3: pw.FlexColumnWidth(1.5),
                    4: pw.FlexColumnWidth(1.5),
                    5: pw.FlexColumnWidth(1.5),
                  },
                  children: [
                    // Header
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: PdfColors.grey300),
                      children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Date',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Receipt No',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Principal',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Interest',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Fine',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Total',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    // Data rows
                    ...transactions.map((item) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(item.date),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(item.receiptNo),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text('${item.principal}'),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text('${item.interest}'),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text('${item.fine}'),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text('${item.total}'),
                          ),
                        ],
                      );
                    }).toList(),
                    // Summary row
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: PdfColors.grey100),
                      children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'Total',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(''),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${_calculateTotal(transactions, 'principal')}',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${_calculateTotal(transactions, 'interest')}',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${_calculateTotal(transactions, 'fine')}',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${_calculateTotal(transactions, 'total')}',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    'Generated on: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey500),
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF
      final bytes = await pdf.save();
      await Printing.sharePdf(
        bytes: bytes,
        filename:
            'Transaction_Summary_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } catch (e) {
      BotToast.showText(
        text: 'Error generating PDF: $e',
        contentColor: Colors.red.withOpacity(0.8),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }
  }

  String _calculateTotal(List<TransactionDummy> transactions, String field) {
    double total = 0.0;
    for (var item in transactions) {
      switch (field) {
        case 'principal':
          total += double.tryParse(item.principal) ?? 0;
          break;
        case 'interest':
          total += double.tryParse(item.interest) ?? 0;
          break;
        case 'fine':
          total += double.tryParse(item.fine) ?? 0;
          break;
        case 'total':
          total += double.tryParse(item.total) ?? 0;
          break;
      }
    }
    return total.toStringAsFixed(2);
  }

  Widget _buildTableHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          _buildHeaderCell('Loan No'),
          _buildHeaderCell('Date'),
          _buildHeaderCell('Total Amt'),
          _buildHeaderCell('Principal'),
          _buildHeaderCell('Inst Amt'),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title) {
    return Expanded(
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          color: Colors.amber,
          fontWeight: FontWeight.bold,
          fontSize: 14.sp,
        ),
      ),
    );
  }

  Widget _buildTableRow({
    required String rct,
    required String date,
    required String total,
    required String principal,
    required String inst,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[800]!)),
      ),
      child: Row(
        children: [
          _buildRowCell(rct),
          _buildRowCell(date),
          _buildRowCell('$total'),
          _buildRowCell('$principal'),
          _buildRowCell('$inst'),
        ],
      ),
    );
  }

  Widget _buildRowCell(String value) {
    return Expanded(
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class TransactionDummy {
  final String date;
  final String receiptNo;
  final String receiptDate;
  final String principal;
  final String interest;
  final String fine;
  final String total;

  TransactionDummy({
    required this.date,
    required this.receiptNo,
    required this.receiptDate,
    required this.principal,
    required this.interest,
    required this.fine,
    required this.total,
  });
}
