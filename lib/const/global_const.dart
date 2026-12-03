class ApiConstant {
  static const String BASEURL = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://nachiyar.ifincloud.in/customerapi/',
  );
  static const String LOGIN = 'login.php';
  static const String DASHBOARD = 'dashboard.php';
  static const String VIEWLOAN = 'viewloan.php';
  static const String FULLVIEW = 'loanfullview.php';
  static const String PROFILEVIEW = 'customer-profile.php';
  static const String mfinlist = 'mfinlist.php';

  /// Supports build-time injection via `--dart-define=RAZORPAY_KEY_ID=...`
  /// Note: Razorpay Key ID is a public identifier; never embed the Razorpay Key Secret in client code.
  static const String RAZORPAY_KEY_ID = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_live_U3v4EFyUNTxfqM',
  );
}
