import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { en, ta }

const String _kLanguagePrefKey = 'app_language_code';

class LanguageController extends StateNotifier<AppLanguage> {
  LanguageController() : super(AppLanguage.en) {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kLanguagePrefKey);
      if (saved == 'ta') {
        state = AppLanguage.ta;
      } else {
        state = AppLanguage.en;
      }
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (state == lang) return;
    state = lang;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kLanguagePrefKey,
        lang == AppLanguage.ta ? 'ta' : 'en',
      );
    } catch (_) {}
  }

  Future<void> toggle() async {
    await setLanguage(
      state == AppLanguage.en ? AppLanguage.ta : AppLanguage.en,
    );
  }
}

final languageProvider =
    StateNotifierProvider<LanguageController, AppLanguage>(
      (ref) => LanguageController(),
    );

/// Compact, zero-overflow EN | தமிழ் switcher pill matching the Nachiyar theme.
class LanguageTogglePill extends ConsumerWidget {
  final bool compact;

  const LanguageTogglePill({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final controller = ref.read(languageProvider.notifier);
    final isTamil = lang == AppLanguage.ta;

    return GestureDetector(
      onTap: () => controller.toggle(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: NachiyarColors.navyDeep.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: NachiyarColors.goldBright.withValues(alpha: 0.75),
            width: 1.1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _langChip('EN', !isTamil, compact),
            const SizedBox(width: 3),
            _langChip('த', isTamil, compact),
          ],
        ),
      ),
    );
  }

  Widget _langChip(String label, bool active, bool compact) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        gradient: active ? NachiyarGradients.goldButton : null,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: GoogleFonts.hindMadurai(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w800,
          color: active ? NachiyarColors.ink : NachiyarColors.goldCard,
          height: 1.1,
        ),
      ),
    );
  }
}

class AppStrings {
  final AppLanguage lang;

  const AppStrings(this.lang);

  bool get isTa => lang == AppLanguage.ta;

  String t(String en, String ta) => isTa ? ta : en;

  // Navigation
  String get navHome => t('Home', 'முகப்பு');
  String get navLoans => t('Loans', 'கடன்கள்');
  String get navCalculator => t('Calculator', 'கணக்கிடு');
  String get navBranches => t('BranchList', 'கிளைகள்');

  // Splash & Auth
  String get appTagline =>
      t('Secure & Smart Gold Loans', 'பாதுகாப்பான தங்கக் கடன்');
  String get login => t('Login', 'உள்நுழை');
  String get createNew => t('Create New', 'புதிய கணக்கு');
  String get phoneNumber => t('Phone Number', 'மொபைல் எண்');
  String get password => t('Password', 'கடவுச்சொல்');
  String get registeredPhone =>
      t('Registered Phone Number', 'பதிவு செய்த மொபைல் எண்');
  String get createNewInfo => t(
    'Existing customers can enter their registered mobile number to verify via OTP and create a login password.',
    'ஏற்கனவே உள்ள வாடிக்கையாளர்கள் பதிவு செய்த மொபைல் எண்ணை உள்ளிட்டு OTP மூலம் புதிய கடவுச்சொல் உருவாக்கலாம்.',
  );
  String get sendOtp => t('Send OTP', 'OTP அனுப்பு');
  String get validPhoneError => t(
    'Please enter a valid 10-digit phone number',
    'சரியான 10 இலக்க மொபைல் எண்ணை உள்ளிடவும்',
  );
  String get verifyOtp => t('Verify OTP', 'OTP சரிபார்ப்பு');
  String enterOtpSentTo(String phone) => t(
    'Enter the 6-digit OTP sent to\n+91 $phone',
    '+91 $phone எண்ணிற்கு அனுப்பப்பட்ட\n6 இலக்க OTP-ஐ உள்ளிடவும்',
  );
  String get didntReceiveOtp => t("Didn't receive OTP? ", 'OTP வரவில்லையா? ');
  String resendIn(int sec) => t('Resend in ${sec}s', '${sec}வி-ல் மீண்டும்');
  String get resendOtp => t('Resend OTP', 'மீண்டும் அனுப்பு');
  String otpResentTo(String phone) =>
      t('OTP resent to +91 $phone', '+91 $phone-க்கு மீண்டும் OTP அனுப்பப்பட்டது');
  String get enterSixDigitOtp =>
      t('Please enter the 6-digit OTP', '6 இலக்க OTP-ஐ உள்ளிடவும்');
  String get verifyAndContinue => t('Verify & Continue', 'சரிபார்த்து தொடரவும்');
  String get createPassword => t('Create Password', 'கடவுச்சொல் உருவாக்கு');
  String setNewPasswordFor(String phone) => t(
    'Set a new login password for\n+91 $phone',
    '+91 $phone எண்ணிற்கு புதிய\nகடவுச்சொல் அமைக்கவும்',
  );
  String get newPassword => t('New Password', 'புதிய கடவுச்சொல்');
  String get confirmPassword => t('Confirm Password', 'கடவுச்சொல் உறுதி');
  String get fillBothPasswords => t(
    'Please fill in both password fields',
    'இரு கடவுச்சொல் பெட்டிகளையும் நிரப்பவும்',
  );
  String get minPasswordLen => t(
    'Password must be at least 4 characters',
    'கடவுச்சொல் குறைந்தது 4 எழுத்துகள் இருக்க வேண்டும்',
  );
  String get passwordsMismatch =>
      t('Passwords do not match', 'கடவுச்சொற்கள் பொருந்தவில்லை');
  String get passwordCreated => t(
    'Password created successfully! Please login.',
    'கடவுச்சொல் உருவாக்கப்பட்டது! உள்நுழையவும்.',
  );
  String get savePassword => t('Save Password', 'கடவுச்சொல் சேமி');

  // Dashboard
  String get welcomeBack => t('Welcome back, ', 'நல்வரவு, ');
  String get noCustomer => t('No Customer', 'வாடிக்கையாளர் இல்லை');
  String get currentLoan => t('Current Loan', 'நடப்பு கடன்');
  String get goldRate916Only => t('916 Gold Rate (only)', '916 தங்க விலை');
  String get quickLoans => t('Loans', 'கடன்கள்');
  String get quickViewAll => t('View All', 'அனைத்தும்');
  String get quickCalculator => t('Calculator', 'கணக்கிடு');
  String get quickEstimate => t('Estimate', 'மதிப்பீடு');
  String get quickBranches => t('Branches', 'கிளைகள்');
  String get quickNearYou => t('Near You', 'அருகில்');
  String get forMoreInfo => t('For More Information', 'மேலும் தகவலுக்கு');
  String get visit => t('Visit', 'பார்க்க');
  String get confirmLogout => t('Confirm Logout', 'வெளியேற உறுதி செய்க');
  String get logoutPrompt => t(
    'Are you sure you want to logout?',
    'நீங்கள் வெளியேற விரும்புகிறீர்களா?',
  );
  String get cancel => t('Cancel', 'ரத்து செய்');
  String get logout => t('Logout', 'வெளியேறு');
  String get logoutUpper => t('LOGOUT', 'வெளியேறு');

  // Profile
  String get customerProfile => t('Customer Profile', 'வாடிக்கையாளர் விவரம்');
  String get noProfileData =>
      t('No profile data found', 'வாடிக்கையாளர் விவரம் இல்லை');
  String get customerId => t('Customer ID', 'வாடிக்கையாளர் எண்');
  String get contactDetails => t('Contact Details', 'தொடர்பு விவரம்');
  String get branch => t('Branch', 'கிளை');
  String get phone => t('Phone', 'மொபைல் எண்');
  String get address => t('Address', 'முகவரி');
  String get noAddress => t('No Address', 'முகவரி இல்லை');
  String get noPhone => t('No phone no', 'மொபைல் எண் இல்லை');
  String get noCustomerId => t('No customerid', 'வாடிக்கையாளர் எண் இல்லை');
  String get updateProfilePhoto =>
      t('Update Profile Photo', 'சுயவிவரப் படம் மாற்று');
  String get editPhoto => t('Edit Photo', 'படம் மாற்று');
  String get takePhoto => t('Take Photo (Camera)', 'கேமராவில் படம் எடு');
  String get chooseFromGallery =>
      t('Choose from Gallery', 'கேலரியில் இருந்து தேர்வு');
  String get removePhoto => t('Remove Photo', 'படத்தை நீக்கு');
  String get adjustPhotoHint => t(
    'Pinch to zoom & drag to fit inside the circle',
    'வட்டத்திற்குள் பொருந்த விரலால் இழுத்து பெரிதாக்கவும்',
  );
  String get rotate => t('Rotate', 'சுழற்று');
  String get reset => t('Reset', 'மீட்டமை');
  String get savePhoto => t('Save & Upload', 'சேமி & பதிவேற்று');
  String get photoUpdated => t(
    'Profile photo updated successfully',
    'சுயவிவரப் படம் வெற்றிகரமாக மாற்றப்பட்டது',
  );
  String get photoRemoved =>
      t('Profile photo removed', 'சுயவிவரப் படம் நீக்கப்பட்டது');
  String get photoPickFailed => t(
    'Unable to load selected photo. Please try again.',
    'தேர்ந்தெடுத்த படத்தை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
  );

  // Loans List
  String get customerLoans => t('Customer Loans', 'வாடிக்கையாளர் கடன்கள்');
  String get noLoansFound => t('No loans found', 'கடன்கள் இல்லை');
  String get loanNumber => t('Loan Number', 'கடன் எண்');
  String get loanType => t('Loan Type', 'கடன் வகை');
  String get loanAmount => t('Loan Amount', 'கடன் தொகை');
  String get interestShort => t('Int', 'வட்டி');
  String get branchName => t('Branch Name', 'கிளை பெயர்');
  String get view => t('View', 'பார்க்க');
  String statusLabel(String status) {
    final lower = status.trim().toLowerCase();
    if (lower == 'active') return t('Active', 'செயலில்');
    if (lower == 'closed') return t('Closed', 'முடிந்தது');
    return status;
  }

  // Loan Full Details
  String get loanDetails => t('Loan Details', 'கடன் விவரம்');
  String get loanNo => t('Loan No', 'கடன் எண்');
  String get status => t('Status', 'நிலை');
  String get customerInfo => t('Customer Info', 'வாடிக்கையாளர் தகவல்');
  String get name => t('Name', 'பெயர்');
  String get loanInfo => t('Loan Info', 'கடன் தகவல்');
  String get loanDate => t('Loan Date', 'கடன் தேதி');
  String get loanRenewalDate => t('Loan Renewal Date', 'புதுப்பிப்பு தேதி');
  String get interest => t('Interest', 'வட்டி விகிதம்');
  String get validPeriod => t('Valid Period', 'கால அளவு');
  String get months => t('Months', 'மாதங்கள்');
  String get interestAfterValidity =>
      t('Interest after Validity', 'காலாவதிக்கு பின் வட்டி');
  String get principalAmount => t('Principal amount', 'அசல் தொகை');
  String get remainingPrincipal =>
      t('Remaining Principal Balance', 'மீதமுள்ள அசல்');
  String get interestPerMonth => t('Interest amount / Month', 'மாத வட்டி');
  String get interestPerDay => t('Interest amount / day', 'நாள் வட்டி');
  String get remainingInterest =>
      t('Remaining Interest Balance', 'மீதமுள்ள வட்டி');
  String get loanClosure => t('Loan Closure', 'கடன் முடிப்பு');
  String get schemeName => t('Scheme Name', 'திட்டப் பெயர்');
  String get attachments => t('Attachments', 'ஆவணங்கள்');
  String get payNow => t('Pay Now', 'இப்போது செலுத்து');
  String get closed => t('Closed', 'முடிந்தது');
  String get transactionSummary =>
      t('Transaction Summary', 'பரிவர்த்தனை சுருக்கம்');
  String get colDate => t('Date', 'தேதி');
  String get colRcpt => t('Rcpt No', 'ரசீது');
  String get colPrin => t('Prin', 'அசல்');
  String get colInt => t('Int', 'வட்டி');
  String get colFine => t('Fine', 'அபராதம்');
  String get colTotal => t('Total', 'மொத்தம்');
  String get noTransactions =>
      t('No Transactions Found', 'பரிவர்த்தனைகள் இல்லை');
  String get dueHistory => t('Due History', 'தவணை வரலாறு');
  String get loanPayment => t('Loan Payment', 'கடன் செலுத்தல்');
  String get interestAmountOpt => t('Interest Amount', 'வட்டித் தொகை');
  String get partialAmountOpt => t('Partial Amount', 'பகுதித் தொகை');
  String get enterPartialAmount =>
      t('Enter Partial Amount', 'பகுதித் தொகை உள்ளிடவும்');
  String maxAmountLabel(String amt) => t('Max ₹ $amt', 'அதிகபட்சம் ₹ $amt');
  String enterLessThan(String amt) =>
      t('Enter amount ≤ ₹$amt', '₹$amt-க்குள் உள்ளிடவும்');
  String payableWithinInterest(String amt) => t(
    'Payable within interest amount (₹$amt)',
    'வட்டித் தொகைக்குள் (₹$amt) செலுத்தலாம்',
  );

  // Calculator
  String get goldLoanCalculator =>
      t('Gold Loan Calculator', 'தங்கக் கடன் கணக்கிடு');
  String get goldLoanEstimator =>
      t('916 Gold Loan Estimator', '916 தங்கக் கடன் மதிப்பீடு');
  String get purity916Only =>
      t('Purity: 22K (916) Only', 'தூய்மை: 22K (916) மட்டும்');
  String get goldWeightRateDetails =>
      t('Gold Weight & Rate Details', 'எடை & விலை விவரம்');
  String get goldRate916Input =>
      t('916 Gold Rate (₹ / gram)', '916 தங்க விலை (₹ / கிராம்)');
  String get goldRateHint =>
      t('Enter 916 gold rate per gram', 'கிராம் 916 விலையை உள்ளிடவும்');
  String get grossWeightInput =>
      t('Gross Weight (grams)', 'மொத்த எடை (கிராம்)');
  String get grossWeightHint =>
      t('Enter total ornament weight', 'மொத்த நகை எடையை உள்ளிடவும்');
  String get deductionInput =>
      t('Stone / Enamel Deduction (grams)', 'கல் / எனாமல் கழிவு (கிராம்)');
  String get deductionHint => t('0 (Optional)', '0 (விருப்பம்)');
  String get calculateEligibleLoan =>
      t('CALCULATE ELIGIBLE LOAN', 'தகுதி கடன் கணக்கிடு');
  String get grossWeight => t('Gross Weight', 'மொத்த எடை');
  String get stoneEnamelDeduction =>
      t('Stone / Enamel Deduction', 'கல் / எனாமல் கழிவு');
  String get netGoldWeight => t('Net Gold Weight (916)', 'நிகர தங்க எடை (916)');
  String get eligibleLoan => t('Eligible Loan', 'தகுதி கடன் தொகை');
  String get netWeightXRate =>
      t('Net Weight × Gold Rate', 'நிகர எடை × தங்க விலை');
  String get perGram => t('gram', 'கிராம்');
  String get gramUnit => t('g', 'கி');
  String get invalidRateError => t(
    'Please enter valid 916 gold rate per gram',
    'சரியான 916 தங்க விலையை உள்ளிடவும்',
  );
  String get invalidGrossError => t(
    'Please enter valid gross weight',
    'சரியான மொத்த எடையை உள்ளிடவும்',
  );
  String get invalidDeductionError => t(
    'Stone / Enamel deduction must be less than gross weight',
    'கழிவு எடை மொத்த எடையை விட குறைவாக இருக்க வேண்டும்',
  );

  // Branch List
  String get branchList => t('Branch List', 'கிளைகள் பட்டியல்');
  String get noBranchesFound => t('No Branches Found', 'கிளைகள் இல்லை');
  String get noAddressDetails =>
      t('No address details available', 'முகவரி விவரம் இல்லை');
}

