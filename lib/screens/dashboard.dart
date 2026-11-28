import 'package:customer_gold_app/screens/branchlist.dart';
import 'package:customer_gold_app/screens/calculate.dart/calculator.dart';
import 'package:customer_gold_app/screens/profile.dart';
import 'package:customer_gold_app/screens/view_customer/view_cus.dart';
import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:customer_gold_app/state/dash_state.dart';
import 'package:customer_gold_app/Screens/login.dart';
import 'package:easy_url_launcher/easy_url_launcher.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:customer_gold_app/services/update_service.dart';
import '../controller/full_view_controller.dart';
import '../controller/login_controller.dart';

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardState>(
      (ref) => DashboardController(ref),
    );

class Dashboard extends HookConsumerWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardControllerProvider);
    final dashboardController = ref.read(dashboardControllerProvider.notifier);
    final currentIndex = useState(0);

    final List<Widget> screens = [
      HomeScreen(),
      CustomerListScreen(),
      // Search(),
      GoldLoanCalculatorScreen(),
      BranchListScreen(),
    ];

    useEffect(() {
      dashboardController.fetchDashboardData(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        UpdateService.checkForUpdate(context: context);
      });
      return null;
    }, []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: screens[currentIndex.value],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex.value,
        onTap: (index) => currentIndex.value = index,
        backgroundColor: const Color(0xFF3338A0),
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color(0xFF9E9E9E),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Loans',
          ),
          // BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate_outlined),
            label: 'Calculator',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge_outlined),
            label: 'BranchList',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashModel = ref.watch(dashProvider);
    final customerDetails = ref.watch(dashProvider2);
    final user = ref.watch(userProvider);
    final controller = ref.read(dashboardControllerProvider.notifier);

    const primaryGold = Color(0xFFFFD700);
    const secondaryGold = Color(0xFFF9D423);

    if (dashModel == null || customerDetails.isEmpty) {
      return Center(
        child: Lottie.asset('animations/goldcoin.json', height: 20.h),
      );
    }

    final customer = dashModel.customer!;
    final customerDetail =
        customerDetails.isNotEmpty ? customerDetails.first : null;

    final List<Map<String, dynamic>> recentTransactions = [
      {
        "label": "Gold Interest Payable",
        "amount": customer.goldRate?.gdays ?? "0",
      },
      {
        "label": "Gold Principal Payable",
        "amount": customer.goldRate?.gdays1 ?? "0",
      },
      {
        "label": "Silver Interest Payable",
        "amount": customer.goldRate?.gdays2 ?? "0",
      },
      {
        "label": "Silver Principal Payable",
        "amount": customer.goldRate?.gdays ?? "0",
      },
    ];
    var profiloeCntrlr = Get.put(FullViewController());
    final profile =
        profiloeCntrlr.profileviewData.isNotEmpty
            ? profiloeCntrlr.profileviewData.first
            : null;

    final userNameState = useState<String>('');

    useEffect(() {
      Future<void> loadName() async {
        final prefs = await SharedPreferences.getInstance();
        final stored = prefs.getString('Name');
        if (stored != null && stored.trim().isNotEmpty) {
          userNameState.value = stored.trim();
        }
      }

      loadName();
      return null;
    }, const []);

    final resolvedName =
        userNameState.value.isNotEmpty
            ? userNameState.value
            : (customerDetail?.name != null &&
                    customerDetail!.name!.trim().isNotEmpty
                ? customerDetail.name!.trim()
                : (user?.name != null && user!.name!.trim().isNotEmpty
                    ? user.name!.trim()
                    : (profile?.name != null && profile!.name!.trim().isNotEmpty
                        ? profile.name!.trim()
                        : '')));

    useEffect(() {
      if (resolvedName.isNotEmpty && userNameState.value.isEmpty) {
        userNameState.value = resolvedName;
        SharedPreferences.getInstance().then((prefs) {
          if ((prefs.getString('Name') ?? '').trim().isEmpty) {
            prefs.setString('Name', resolvedName);
          }
        });
      }
      return null;
    }, [customerDetail, user, profile]);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeHeader(primaryGold, resolvedName),
              SizedBox(height: 1.5.h),
              _buildQuickStatsRow(
                context,
                primaryGold,
                secondaryGold,
                int.tryParse(customerDetail?.totalloanamount ?? '0') ?? 0,
                int.tryParse(customerDetail?.activeGoldLoans ?? '0') ?? 0,
                customer.goldRate,
              ),

              SizedBox(height: 2.h),
              GestureDetector(
                onTap: () async {
                  await EasyLauncher.sendToWhatsApp(
                    phone: '+919095909311',
                    message: 'Hello, I am interested in your services.',
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/nachiyar_banner.png',
                    height: 30.h,
                    width: 170.w,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(Color goldColor, String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Avatar (left)
            GestureDetector(
              onTap: () => Get.to(() => ProfileScreen()),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF3338A0).withOpacity(0.25),
                    width: 2,
                  ),
                ),
                child: const CircleAvatar(
                  backgroundImage: AssetImage('assets/images/profile.jpg'),
                  radius: 20,
                ),
              ),
            ),

            // Center Logo
            Expanded(
              child: Center(
                child: SizedBox(
                  height: 8.h,
                  child: Image.asset(
                    'assets/images/NpLogo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Logout Button (right)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: Get.context!,
                  barrierDismissible: false,
                  builder: (context) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Text(
                        'Confirm Logout',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      content: Text(
                        'Are you sure you want to logout?',
                        style: GoogleFonts.poppins(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.poppins(color: Colors.grey),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3338A0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.clear();
                            if (context.mounted) {
                              Navigator.pop(context);
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (_) => Login()),
                                (route) => false,
                              );
                            }
                          },
                          child: Text(
                            'Logout',
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF3338A0).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.logout_outlined,
                  color: const Color.fromARGB(255, 190, 47, 3),
                  size: 20.sp,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 1.2.h),

        // User Greeting Section with Name
        GestureDetector(
          onTap: () => Get.to(() => ProfileScreen()),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.5.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Welcome back, ',
                      style: GoogleFonts.poppins(
                        fontSize: 13.sp,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text('👋', style: TextStyle(fontSize: 12.sp)),
                  ],
                ),
                SizedBox(height: 0.2.h),
                Text(
                  name.isNotEmpty ? name : 'No Customer',
                  style: GoogleFonts.poppins(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3338A0),
                    letterSpacing: 0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatsRow(
    BuildContext context,
    Color primaryGold,
    Color secondaryGold,
    int interstPayable,
    int currentLon,
    dynamic goldPrice,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Current Loan',
            '$currentLon',
            Icons.payment_outlined,
            Color(0xFFE8F5E9),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CustomerListScreen()),
              );
            },
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(child: _buildGoldPriceTracker(primaryGold, goldPrice)),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0B8457), Color(0xFFD4AF37)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD4AF37).withOpacity(0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 16.sp),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: const Color(0xFFFFF1B8),
                    size: 14.sp,
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoanCard({
    required List<Color> cardColor,
    required String loanType,
    required String? principalAmount,
    required String? pledgedAmount,
    String? status,
  }) {
    final displayPrincipal = principalAmount ?? '₹0';
    final displayPledged = pledgedAmount ?? '0g';
    final isGoldLoan = loanType.toLowerCase().contains('gold');

    return Container(
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cardColor,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loanType,
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: Colors.lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status ?? '',
                  style: GoogleFonts.poppins(
                    color: CupertinoColors.white,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildLoanDetailRow('Principal Amount', displayPrincipal),
          SizedBox(height: 2.h),
          _buildLoanDetailRow(
            'Total Pledged ${isGoldLoan ? 'Gold' : 'Silver'}',
            displayPledged,
          ),
        ],
      ),
    );
  }

  Widget _buildLoanDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.sp),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> txn) {
    final Color primaryGold = const Color(0xFFD4AF37);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F2A44).withOpacity(0.7), Color(0xFF1CB5E0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getTransactionIcon(txn['type']),
              color: primaryGold,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn['type'],
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                txn['amount'],
                style: GoogleFonts.poppins(
                  color: _getAmountColor(txn['type']),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getTransactionIcon(String type) {
    switch (type) {
      case 'EMI Payment':
        return Icons.account_balance_wallet;
      case 'New Pledge':
        return Icons.add_circle_outline;
      case 'Gold Valuation':
        return Icons.assessment;
      default:
        return Icons.receipt;
    }
  }

  Color _getAmountColor(String type) {
    return type.contains('Valuation') ? Colors.green : Colors.white;
  }

  Widget _buildGoldPriceTracker(Color goldColor, dynamic goldRate) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF8C4A0E), Color(0xFFFFC107)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFD4AF37).withOpacity(0.25),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Row(
          children: [
            Lottie.asset(
              "animations/goldcoin.json",
              width: 30.sp,
              height: 37.sp,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '916 Gold Rate (only)',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      color: const Color(0xFFFFECB3),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    '₹${goldRate?.gdays ?? 0}/g',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
}
