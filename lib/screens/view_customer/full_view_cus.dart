import 'dart:ui';
import 'package:bot_toast/bot_toast.dart';
import 'package:customer_gold_app/const/global_const.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:customer_gold_app/helper/max_value.dart';
import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/instance_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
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
    final s = AppStrings(ref.watch(languageProvider));
    final razorpay = useMemoized(() => Razorpay());
    var fullviewCntrlr = Get.put(FullViewController());

    /// ------------------ Razorpay handlers ------------------

    void _handlePaymentSuccess(PaymentSuccessResponse response) async {
      BotToast.showText(
        text: "Success ${response.paymentId}",
        contentColor: Colors.green.withValues(alpha: 0.85),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void _handlePaymentError(PaymentFailureResponse response) {
      BotToast.showText(
        text: "Payment Process Cancelled",
        contentColor: Colors.red.withValues(alpha: 0.85),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void _handleExternalWallet(ExternalWalletResponse response) {
      BotToast.showText(
        text: "Wallet: ${response.walletName}",
        contentColor: Colors.green.withValues(alpha: 0.85),
        textStyle: TextStyle(color: Colors.white, fontSize: 14.sp),
      );
    }

    void openCheckout(String? amount) {
      final parsedAmount = double.tryParse((amount ?? '').trim());
      if (parsedAmount == null || !parsedAmount.isFinite || parsedAmount <= 0) {
        BotToast.showText(
          text: "Invalid payment amount",
          contentColor: NachiyarColors.error,
          textStyle: TextStyle(color: Colors.white, fontSize: 13.sp),
        );
        return;
      }

      final customerContact =
          (pno ?? '').trim().isNotEmpty ? '+91${pno!.trim()}' : '';
      final options = <String, dynamic>{
        'key': ApiConstant.RAZORPAY_KEY_ID,
        'amount': parsedAmount.round(),
        'name': 'Naachiyar Gold Finance',
        'description': 'Due Payment',
        if (customerContact.isNotEmpty) 'prefill': {'contact': customerContact},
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

      return () {
        razorpay.clear();
      };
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

      String optionLabel(String option) {
        if (option == "Interest Amount") return s.interestAmountOpt;
        if (option == "Loan Closure") return s.loanClosure;
        return s.partialAmountOpt;
      }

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
                      color: NachiyarColors.paper,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: NachiyarColors.gold,
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: NachiyarColors.navyDeep.withValues(alpha: 0.25),
                          blurRadius: 24,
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
                              Expanded(
                                child: Text(
                                  s.loanPayment,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.marcellus(
                                    fontSize: 17.5.sp,
                                    fontWeight: FontWeight.bold,
                                    color: NachiyarColors.royalDeep,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: NachiyarColors.inkMuted,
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
                                    badgeText = s.maxAmountLabel(
                                      interestAmount,
                                    );
                                  }

                                  final isSelected = selectedType == option;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? NachiyarColors.cream
                                              : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? NachiyarColors.gold
                                                : NachiyarColors.line,
                                        width: isSelected ? 1.6 : 1.0,
                                      ),
                                    ),
                                    child: RadioListTile<String>(
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            flex: 6,
                                            child: Text(
                                              optionLabel(option),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.hindMadurai(
                                                fontSize: 14.sp,
                                                fontWeight:
                                                    isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                color: NachiyarColors.ink,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            flex: 5,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                badgeText,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      isSelected
                                                          ? NachiyarColors
                                                              .royalMid
                                                          : NachiyarColors
                                                              .goldText,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      value: option,
                                      groupValue: selectedType,
                                      activeColor: NachiyarColors.royalMid,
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
                            style: GoogleFonts.hindMadurai(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w700,
                              color: NachiyarColors.ink,
                            ),
                            decoration: InputDecoration(
                              labelText:
                                  selectedType == "Partial Amount"
                                      ? s.enterPartialAmount
                                      : optionLabel(selectedType),
                              labelStyle: GoogleFonts.hindMadurai(
                                fontSize: 13.5.sp,
                                color: NachiyarColors.goldText,
                              ),
                              hintText:
                                  selectedType == "Partial Amount"
                                      ? s.enterLessThan(interestAmount)
                                      : null,
                              hintStyle: GoogleFonts.hindMadurai(
                                fontSize: 13.5.sp,
                                color: NachiyarColors.inkMuted,
                              ),
                              helperText:
                                  selectedType == "Partial Amount"
                                      ? s.payableWithinInterest(interestAmount)
                                      : null,
                              helperStyle: GoogleFonts.hindMadurai(
                                fontSize: 12.sp,
                                color: NachiyarColors.magenta,
                              ),
                              filled: true,
                              fillColor:
                                  selectedType == "Partial Amount"
                                      ? Colors.white
                                      : NachiyarColors.paperMist,
                              prefixIcon: const Icon(
                                Icons.currency_rupee,
                                color: NachiyarColors.royalMid,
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
                                          ? NachiyarColors.gold
                                          : NachiyarColors.line,
                                  width:
                                      selectedType == "Partial Amount"
                                          ? 1.5
                                          : 1.0,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: NachiyarColors.royalMid,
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
                                color: NachiyarColors.magentaTint,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: NachiyarColors.magentaLine,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: NachiyarColors.magenta,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      s.t(
                                        "UPI allows a maximum of ₹1,00,000 per day. For larger amounts, please use Net Banking or Partial Payment.",
                                        "UPI-ல் ஒரு நாளைக்கு அதிகபட்சம் ₹1,00,000 மட்டுமே செலுத்த முடியும். பெரிய தொகைகளுக்கு Net Banking அல்லது Partial Payment-ஐப் பயன்படுத்தவும்.",
                                      ),
                                      style: GoogleFonts.hindMadurai(
                                        fontSize: 12.5.sp,
                                        color: NachiyarColors.magentaDeep,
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
                                  s.cancel,
                                  style: GoogleFonts.hindMadurai(
                                    color: NachiyarColors.inkMuted,
                                    fontSize: 14.5.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: NachiyarColors.goldVibrant,
                                    elevation: 2,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 5.w,
                                      vertical: 1.2.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(
                                        color: NachiyarColors.goldDeep,
                                      ),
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
                                        text: s.t(
                                          "Please enter a valid amount",
                                          "சரியான தொகையை உள்ளிடவும்",
                                        ),
                                        contentColor: NachiyarColors.error,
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
                                        text: s.t(
                                          "Partial amount cannot exceed Interest Amount (₹$interestAmount)",
                                          "பகுதித் தொகை வட்டித் தொகையை (₹$interestAmount) விட அதிகமாக இருக்கக் கூடாது",
                                        ),
                                        contentColor: NachiyarColors.error,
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
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      s.payNow,
                                      style: GoogleFonts.hindMadurai(
                                        color: NachiyarColors.ink,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.5.sp,
                                      ),
                                    ),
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
      backgroundColor: NachiyarColors.paper,

      appBar: NachiyarTheme.appBar(
        title: s.loanDetails,
        titleFontSize: 16.sp,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: NachiyarColors.goldCard),
          onPressed: () => Navigator.pop(context),
        ),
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
        child: Obx(() {
          if (fullviewCntrlr.isLoading.value) {
            return const Center(child: NachiyarGoldLoader());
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
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(4.5.w),
                      decoration: BoxDecoration(
                        gradient: NachiyarGradients.royalHero,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: NachiyarColors.gold,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: NachiyarColors.royalDeep.withValues(
                              alpha: 0.28,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.loanAmount,
                            style: GoogleFonts.hindMadurai(
                              color: NachiyarColors.goldCard,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          SizedBox(height: 0.8.h),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "₹ ${details.hpamount}",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),

                          SizedBox(height: 1.6.h),
                          const AnimatedGoldDivider(height: 1.1),
                          SizedBox(height: 1.4.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: _miniItem(s.loanNo, details.hpl ?? ''),
                              ),
                              SizedBox(width: 2.w),
                              Flexible(
                                child: _miniItem(
                                  s.status,
                                  s.statusLabel(details.status ?? ''),
                                  alignRight: true,
                                  showStatusDot: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(18)),
                        child: FloatingGoldParticles(
                          count: 10,
                          maxOpacity: 0.55,
                        ),
                      ),
                    ),
                  ],
                ),

              SizedBox(height: 3.h),

              /// 👤 CUSTOMER INFO
              _sectionTitle(s.customerInfo),

              _buildCustomerNameCard(details.name ?? '', s.name),

              SizedBox(height: 2.h),

              /// 📄 LOAN DETAILS
              _sectionTitle(s.loanInfo),

              _infoCard([
                // _row("Loan No", details.hpl ?? ''),
                _row(s.loanDate, details.hpdate ?? ''),
                _row(s.loanRenewalDate, renewalDate),
                _row(s.loanAmount, "₹ ${details.hpamount}"),
                _row(
                  s.interest,
                  "${((double.tryParse(details.inter.toString()) ?? 0) * 12).toStringAsFixed(0)} %",
                ),
                _row(s.validPeriod, '${details.mschEdate} ${s.months}'),
                _row(
                  s.interestAfterValidity,
                  "${((double.tryParse(details.mschInter2.toString()) ?? 0) * 12).toStringAsFixed(0)}%",
                ),
                _row(s.principalAmount, "₹${details.hpamount ?? ''}"),
                _row(
                  s.remainingPrincipal,
                  '₹ ${details.hpamount ?? ''}',
                ),
                _row(s.interestPerMonth, "₹ ${details.interest ?? ''}"),
                _row(
                  s.interestPerDay,
                  "₹ ${((double.tryParse(details.interest.toString()) ?? 0) / 30).toStringAsFixed(0)}",
                ),

                _row(
                  s.remainingInterest,
                  '₹ ${details.interest ?? ''}',
                  isHighlight: true,
                ),
                _row(
                  s.loanClosure,
                  (hp + interest) > 0 ? "₹ ${hp + interest}" : "₹ 0",
                  isHighlight: true,
                ),
                _row(s.schemeName, details.mschName ?? ''),
                _row(
                  s.branchName,
                  details.mfin == "NACHIYAR GOLD FINANCE"
                      ? "Sankarankovil"
                      : (details.mfin ?? ''),
                  isLast: true,
                ),
              ]),
              SizedBox(height: 2.h),
              _sectionTitle(s.attachments),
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
                    child:
                        details.status == 'Closed'
                            ? Container(
                              height: 6.h,
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  s.closed,
                                  style: GoogleFonts.hindMadurai(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15.5.sp,
                                  ),
                                ),
                              ),
                            )
                            : GoldShimmerSweep(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 6.h,
                                decoration: BoxDecoration(
                                  gradient: NachiyarGradients.goldButton,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: NachiyarColors.goldDeep,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: NachiyarColors.gold.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        s.payNow,
                                        style: GoogleFonts.hindMadurai(
                                          color: NachiyarColors.ink,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.5.sp,
                                        ),
                                      ),
                                    ),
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
              _sectionTitle(s.transactionSummary),

              Container(
                height: 25.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NachiyarColors.goldBorder),
                  boxShadow: [
                    BoxShadow(
                      color: NachiyarColors.royalDeep.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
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
                      decoration: const BoxDecoration(
                        gradient: NachiyarGradients.navyChrome,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(13),
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: NachiyarColors.gold,
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: _tableHeader(s.colDate)),
                          Expanded(flex: 2, child: _tableHeader(s.colRcpt)),
                          Expanded(flex: 2, child: _tableHeader(s.colPrin)),
                          Expanded(flex: 2, child: _tableHeader(s.colInt)),
                          Expanded(flex: 2, child: _tableHeader(s.colFine)),
                          Expanded(flex: 2, child: _tableHeader(s.colTotal)),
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
                                    horizontal: 1.2.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: NachiyarGradients.goldButton,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.download,
                                        color: NachiyarColors.ink,
                                        size: 14.sp,
                                      ),
                                      SizedBox(width: 0.5.w),
                                      Text(
                                        'PDF',
                                        style: TextStyle(
                                          color: NachiyarColors.ink,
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
                                  s.noTransactions,
                                  style: GoogleFonts.hindMadurai(
                                    color: NachiyarColors.inkMuted,
                                    fontSize: 13.5.sp,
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
                                      color:
                                          index.isEven
                                              ? Colors.white
                                              : NachiyarColors.paper,
                                      border: const Border(
                                        bottom: BorderSide(
                                          color: NachiyarColors.line,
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
              _sectionTitle(s.dueHistory),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NachiyarColors.goldBorder),
                  boxShadow: [
                    BoxShadow(
                      color: NachiyarColors.royalDeep.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children:
                      fullviewCntrlr.dueListDetails.map((e) {
                        return Container(
                          padding: EdgeInsets.all(3.2.w),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: NachiyarColors.line),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  e.paydate ?? '',
                                  style: GoogleFonts.poppins(
                                    color: NachiyarColors.ink,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                "₹${e.amt}",
                                style: GoogleFonts.poppins(
                                  color: NachiyarColors.goldText,
                                  fontSize: 14.sp,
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
      ),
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
      padding: EdgeInsets.only(bottom: 1.2.h),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 2.2.h,
            decoration: BoxDecoration(
              gradient: NachiyarGradients.magentaAccent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.marcellus(
                color: NachiyarColors.royalDeep,
                fontSize: 15.5.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: NachiyarColors.goldBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: NachiyarColors.royalDeep.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: GoogleFonts.hindMadurai(
            color: NachiyarColors.goldCard,
            fontWeight: FontWeight.bold,
            fontSize: 13.sp,
          ),
        ),
      ),
    );
  }

  Widget _tableCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: NachiyarColors.ink,
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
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
      margin: isHighlight ? EdgeInsets.symmetric(vertical: 0.6.h) : null,
      padding: EdgeInsets.symmetric(
        vertical: 1.2.h,
        horizontal: isHighlight ? 3.w : 0,
      ),
      decoration: BoxDecoration(
        gradient: isHighlight ? NachiyarGradients.magentaAccent : null,
        borderRadius: isHighlight ? BorderRadius.circular(10) : null,
        border:
            isLast || isHighlight
                ? null
                : const Border(
                  bottom: BorderSide(color: NachiyarColors.line, width: 1),
                ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 6,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.hindMadurai(
                color: isHighlight ? Colors.white : NachiyarColors.inkMuted,
                fontSize: 14.sp,
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Flexible(
            flex: 4,
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: isHighlight ? NachiyarColors.goldCard : NachiyarColors.ink,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerNameCard(String customerName, String nameLabel) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFDF7),
            Color(0xFFFFF4D2),
            NachiyarColors.goldCream,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NachiyarColors.gold, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: NachiyarColors.goldDeep.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.5),
        child: Stack(
          children: [
            Positioned(
              top: -18,
              right: -18,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: NachiyarColors.gold.withValues(alpha: 0.16),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 5,
                  height: 8.5.h,
                  decoration: const BoxDecoration(
                    gradient: NachiyarGradients.royalHero,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.8.w,
                      vertical: 1.6.h,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: NachiyarGradients.royalHero,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: NachiyarColors.goldVibrant,
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: NachiyarColors.royalDeep.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: NachiyarColors.goldBright,
                            size: 23,
                          ),
                        ),
                        SizedBox(width: 3.5.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                nameLabel,
                                style: GoogleFonts.hindMadurai(
                                  color: NachiyarColors.goldText,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              SizedBox(height: 0.2.h),
                              Text(
                                customerName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: NachiyarColors.royalDeep,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.72),
                            shape: BoxShape.circle,
                            border: Border.all(color: NachiyarColors.gold),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: NachiyarColors.goldDeep,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniItem(
    String title,
    String value, {
    bool alignRight = false,
    bool showStatusDot = false,
  }) {
    return Column(
      crossAxisAlignment:
          alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.hindMadurai(
            color: NachiyarColors.onDarkMuted,
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 0.5.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment:
              alignRight ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 3.4.w, vertical: 0.55.h),
            decoration: BoxDecoration(
              color: NachiyarColors.navyDeep.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: NachiyarColors.goldBright.withValues(alpha: 0.65),
                width: 1.1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showStatusDot) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: NachiyarColors.goldBright,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: NachiyarColors.goldBright.withValues(
                            alpha: 0.8,
                          ),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 1.6.w),
                ],
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    color: NachiyarColors.goldBright,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageCard(String? img) {
    final safeName = (img ?? '').trim();
    final hasValidImage =
        safeName.isNotEmpty &&
        !safeName.contains('..') &&
        !safeName.contains('/');
    return Expanded(
      child: Container(
        height: 14.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: NachiyarColors.cream,
          border: Border.all(color: NachiyarColors.goldBorder, width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child:
              hasValidImage
                  ? Image.network(
                    'https://darsana.ifon.in/user/${Uri.encodeComponent(safeName)}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image,
                        color: NachiyarColors.goldDeep,
                      );
                    },
                  )
                  : const Icon(Icons.image, color: NachiyarColors.goldDeep),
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
