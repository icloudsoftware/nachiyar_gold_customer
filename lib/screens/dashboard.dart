import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/provider/profile_photo_provider.dart';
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
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/customer_avatar.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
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
    final s = AppStrings(ref.watch(languageProvider));
    final currentIndex = useState(0);

    final List<Widget> screens = [
      HomeScreen(onNavigateTab: (index) => currentIndex.value = index),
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
      backgroundColor: NachiyarColors.paper,
      body: screens[currentIndex.value],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.navyChrome,
          border: Border(
            top: BorderSide(color: NachiyarColors.gold, width: 2.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x330B1739),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex.value,
          onTap: (index) => currentIndex.value = index,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: NachiyarColors.goldBright,
          unselectedItemColor: NachiyarColors.onDarkMuted,
          selectedLabelStyle: GoogleFonts.hindMadurai(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: GoogleFonts.hindMadurai(
            fontWeight: FontWeight.w500,
            fontSize: 11.5,
          ),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: s.navHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              activeIcon: const Icon(Icons.account_balance_wallet_rounded),
              label: s.navLoans,
            ),
            // BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calculate_outlined),
              activeIcon: const Icon(Icons.calculate_rounded),
              label: s.navCalculator,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.badge_outlined),
              activeIcon: const Icon(Icons.badge_rounded),
              label: s.navBranches,
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends HookConsumerWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashModel = ref.watch(dashProvider);
    final customerDetails = ref.watch(dashProvider2);
    final user = ref.watch(userProvider);
    final controller = ref.read(dashboardControllerProvider.notifier);
    final s = AppStrings(ref.watch(languageProvider));

    const primaryGold = Color(0xFFFFD700);
    const secondaryGold = Color(0xFFF9D423);

    if (dashModel == null || customerDetails.isEmpty) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: const Center(child: NachiyarGoldLoader()),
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
        await ref
            .read(profilePhotoProvider.notifier)
            .loadForCurrentUser(prefs.getString('Mobile'));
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
      backgroundColor: NachiyarColors.paper,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(context, ref, primaryGold, resolvedName, s),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4.w, 1.6.h, 4.w, 1.4.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GoldEntrance(
                      delay: const Duration(milliseconds: 60),
                      child: _buildQuickStatsRow(
                        context,
                        primaryGold,
                        secondaryGold,
                        int.tryParse(customerDetail?.totalloanamount ?? '0') ??
                            0,
                        int.tryParse(customerDetail?.activeGoldLoans ?? '0') ??
                            0,
                        customer.goldRate,
                        s,
                      ),
                    ),
                    SizedBox(height: 1.4.h),
                    Flexible(
                      child: GoldEntrance(
                        delay: const Duration(milliseconds: 140),
                        child: Center(
                          child: GestureDetector(
                            onTap: () async {
                              await EasyLauncher.sendToWhatsApp(
                                phone: '+919095909311',
                                message:
                                    'Hello, I am interested in your services.',
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: NachiyarColors.royalDeep.withValues(
                                      alpha: 0.18,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              foregroundDecoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: NachiyarColors.gold,
                                  width: 1.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: AspectRatio(
                                  aspectRatio: 1024 / 682,
                                  child: Image.asset(
                                    'assets/images/nachiyar_banner.png',
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 1.4.h),
                    GoldEntrance(
                      delay: const Duration(milliseconds: 210),
                      child: _buildQuickActionsRow(context, s),
                    ),
                    SizedBox(height: 1.2.h),
                    GoldEntrance(
                      delay: const Duration(milliseconds: 270),
                      child: _buildSupportStrip(s),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsRow(BuildContext context, AppStrings s) {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionTile(
            title: s.quickLoans,
            subtitle: s.quickViewAll,
            icon: Icons.account_balance_wallet_rounded,
            gradient: NachiyarGradients.royalHero,
            borderColor: NachiyarColors.gold,
            shadowColor: NachiyarColors.royalDeep,
            iconBg: NachiyarColors.gold.withValues(alpha: 0.22),
            iconBorder: NachiyarColors.goldCard.withValues(alpha: 0.55),
            iconColor: NachiyarColors.goldCard,
            titleColor: Colors.white,
            subtitleColor: NachiyarColors.goldCard,
            orbColor: NachiyarColors.goldBright.withValues(alpha: 0.14),
            onTap: () {
              if (onNavigateTab != null) {
                onNavigateTab!(1);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CustomerListScreen()),
                );
              }
            },
          ),
        ),
        SizedBox(width: 2.6.w),
        Expanded(
          child: _buildQuickActionTile(
            title: s.quickCalculator,
            subtitle: s.quickEstimate,
            icon: Icons.calculate_rounded,
            gradient: NachiyarGradients.goldPanel,
            borderColor: NachiyarColors.goldDeep,
            shadowColor: NachiyarColors.goldDeep,
            iconBg: NachiyarColors.navyDeep.withValues(alpha: 0.88),
            iconBorder: NachiyarColors.goldCream.withValues(alpha: 0.7),
            iconColor: NachiyarColors.goldBright,
            titleColor: NachiyarColors.ink,
            subtitleColor: NachiyarColors.goldInk,
            orbColor: Colors.white.withValues(alpha: 0.25),
            onTap: () {
              if (onNavigateTab != null) {
                onNavigateTab!(2);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GoldLoanCalculatorScreen(),
                  ),
                );
              }
            },
          ),
        ),
        SizedBox(width: 2.6.w),
        Expanded(
          child: _buildQuickActionTile(
            title: s.quickBranches,
            subtitle: s.quickNearYou,
            icon: Icons.location_on_rounded,
            gradient: NachiyarGradients.magentaAccent,
            borderColor: NachiyarColors.gold,
            shadowColor: NachiyarColors.magenta,
            iconBg: Colors.white.withValues(alpha: 0.18),
            iconBorder: NachiyarColors.goldCard.withValues(alpha: 0.55),
            iconColor: NachiyarColors.goldCard,
            titleColor: Colors.white,
            subtitleColor: NachiyarColors.magentaSoft,
            orbColor: NachiyarColors.goldBright.withValues(alpha: 0.16),
            onTap: () {
              if (onNavigateTab != null) {
                onNavigateTab!(3);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BranchListScreen()),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required Color borderColor,
    required Color shadowColor,
    required Color iconBg,
    required Color iconBorder,
    required Color iconColor,
    required Color titleColor,
    required Color subtitleColor,
    required Color orbColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.25),
            boxShadow: [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.26),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              children: [
                Positioned(
                  top: -16,
                  right: -16,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: orbColor,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 1.15.h,
                    horizontal: 2.2.w,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            color: iconBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: iconBorder, width: 1.1),
                          ),
                          child: Icon(icon, color: iconColor, size: 16.5.sp),
                        ),
                      ),
                      SizedBox(height: 0.65.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          maxLines: 1,
                          style: GoogleFonts.hindMadurai(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                            height: 1.15,
                          ),
                        ),
                      ),
                      SizedBox(height: 0.15.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          style: GoogleFonts.hindMadurai(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                            height: 1.1,
                          ),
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
  }

  Widget _buildSupportStrip(AppStrings s) {
    return GestureDetector(
      onTap: () async {
        await EasyLauncher.url(
          url: 'https://www.nachiyargoldfinancepvtltd.com/',
        );
      },
      child: GoldShimmerSweep(
        duration: const Duration(milliseconds: 3400),
        borderRadius: BorderRadius.circular(15),
        opacity: 0.28,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.15.h),
          decoration: BoxDecoration(
            gradient: NachiyarGradients.navyChrome,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: NachiyarColors.gold, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.navyDeep.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: NachiyarColors.gold.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NachiyarColors.goldCard.withValues(alpha: 0.55),
                  ),
                ),
                child: Icon(
                  Icons.language_rounded,
                  color: NachiyarColors.goldBright,
                  size: 17.sp,
                ),
              ),
              SizedBox(width: 2.8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.forMoreInfo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.marcellus(
                        color: NachiyarColors.goldCard,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'www.nachiyargoldfinancepvtltd.com',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 3.w,
                  vertical: 0.7.h,
                ),
                decoration: BoxDecoration(
                  gradient: NachiyarGradients.goldButton,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: NachiyarColors.goldDeep),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.visit,
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.ink,
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    Icon(
                      Icons.open_in_new_rounded,
                      color: NachiyarColors.ink,
                      size: 12.5.sp,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(
    BuildContext context,
    WidgetRef ref,
    Color goldColor,
    String name,
    AppStrings s,
  ) {
    final topInset = MediaQuery.of(context).padding.top;
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(4.w, topInset + 1.0.h, 4.w, 1.7.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                NachiyarColors.navyDeep,
                NachiyarColors.navyMid,
                NachiyarColors.royalDeep,
                NachiyarColors.royalMid,
              ],
              stops: [0.0, 0.35, 0.72, 1.0],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
            border: const Border(
              bottom: BorderSide(color: NachiyarColors.gold, width: 2.5),
            ),
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.navyDeep.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Avatar (left)
                  Builder(
                    builder: (context) {
                      final profilePhotoBytes = ref.watch(profilePhotoProvider);
                      return GestureDetector(
                        onTap: () => Get.to(() => ProfileScreen()),
                        child: Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: NachiyarGradients.goldButton,
                            boxShadow: [
                              BoxShadow(
                                color: NachiyarColors.gold.withValues(
                                  alpha: 0.45,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: CustomerAvatar(
                            photoBytes: profilePhotoBytes,
                            size: 42,
                          ),
                        ),
                      );
                    },
                  ),

                  // Center Transparent Logo with subtle breathing gold aura
                  Expanded(
                    child: Center(
                      child: GoldAuraPulse(
                        padding: EdgeInsets.zero,
                        glowOpacity: 0.22,
                        child: SizedBox(
                          height: 8.8.h,
                          child: Image.asset(
                            'assets/images/NpLogo_transparent.png',
                            fit: BoxFit.contain,
                          ),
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
                        backgroundColor: NachiyarColors.paper,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: NachiyarColors.goldBorder,
                            width: 1.2,
                          ),
                        ),
                        title: Text(
                          s.confirmLogout,
                          style: GoogleFonts.marcellus(
                            fontWeight: FontWeight.bold,
                            color: NachiyarColors.royalDeep,
                          ),
                        ),
                        content: Text(
                          s.logoutPrompt,
                          style: GoogleFonts.hindMadurai(
                            color: NachiyarColors.inkMuted,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              s.cancel,
                              style: GoogleFonts.hindMadurai(
                                color: NachiyarColors.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NachiyarColors.magenta,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final savedLang = prefs.getString(
                                'app_language_code',
                              );
                              final savedPhotos =
                                  ProfilePhotoController.snapshotSavedPhotos(
                                    prefs,
                                  );
                              await prefs.clear();
                              if (savedLang != null) {
                                await prefs.setString(
                                  'app_language_code',
                                  savedLang,
                                );
                              }
                              await ProfilePhotoController.restoreSavedPhotos(
                                prefs,
                                savedPhotos,
                              );
                              ref
                                  .read(profilePhotoProvider.notifier)
                                  .clearInMemory();
                              ref.read(dashProvider.notifier).state = null;
                              ref.read(dashProvider2.notifier).state = [];
                              ref.read(userProvider.notifier).state = null;
                              if (Get.isRegistered<FullViewController>()) {
                                Get.find<FullViewController>()
                                    .clearSessionData();
                              }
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
                              s.logout,
                              style: GoogleFonts.hindMadurai(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(2.3.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: NachiyarColors.goldCard.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Icon(
                    Icons.logout_outlined,
                    color: NachiyarColors.goldCard,
                    size: 19.sp,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.1.h),
          const AnimatedGoldDivider(height: 1.2),
          SizedBox(height: 1.0.h),

          // Integrated User Greeting Section with Name
          GestureDetector(
            onTap: () => Get.to(() => ProfileScreen()),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 4.5.h,
                  decoration: BoxDecoration(
                    gradient: NachiyarGradients.goldHeader,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.welcomeBack,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hindMadurai(
                                fontSize: 13.5.sp,
                                color: NachiyarColors.goldCard,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text('👋', style: TextStyle(fontSize: 12.sp)),
                        ],
                      ),
                      SizedBox(height: 0.15.h),
                      Text(
                        name.isNotEmpty ? name : s.noCustomer,
                        style: GoogleFonts.marcellus(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 2.w),
                const LanguageTogglePill(compact: true),
                SizedBox(width: 2.w),
                Container(
                  padding: EdgeInsets.all(1.8.w),
                  decoration: BoxDecoration(
                    color: NachiyarColors.gold.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: NachiyarColors.goldCard.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: NachiyarColors.goldCard,
                    size: 16.sp,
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
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            child: FloatingGoldParticles(count: 14, maxOpacity: 0.55),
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
    AppStrings s,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildStatCard(
              s.currentLoan,
              '$currentLon',
              Icons.payment_outlined,
              Color(0xFFE8F5E9),
              () {
                if (onNavigateTab != null) {
                  onNavigateTab!(1);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerListScreen(),
                    ),
                  );
                }
              },
            ),
          ),
          SizedBox(width: 2.8.w),
          Expanded(child: _buildGoldPriceTracker(primaryGold, goldPrice, s)),
        ],
      ),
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
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(3.2.w),
          decoration: BoxDecoration(
            gradient: NachiyarGradients.royalHero,
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.royalDeep.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: NachiyarColors.gold, width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: NachiyarColors.gold.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: NachiyarColors.goldCard.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: NachiyarColors.goldCard,
                      size: 16.sp,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: NachiyarColors.goldCard,
                    size: 14.sp,
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Text(
                value,
                style: GoogleFonts.hindMadurai(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 0.3.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  style: GoogleFonts.hindMadurai(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: NachiyarColors.goldCard,
                  ),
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

  Widget _buildGoldPriceTracker(
    Color goldColor,
    dynamic goldRate,
    AppStrings s,
  ) {
    return GoldShimmerSweep(
      duration: const Duration(milliseconds: 3000),
      borderRadius: BorderRadius.circular(16),
      opacity: 0.34,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.w),
        decoration: BoxDecoration(
          gradient: NachiyarGradients.goldPanel,
          boxShadow: [
            BoxShadow(
              color: NachiyarColors.goldDeep.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: NachiyarColors.goldDeep, width: 1.3),
        ),
        child: Center(
          child: Row(
            children: [
              Lottie.asset(
                "animations/goldcoin.json",
                width: 26.sp,
                height: 34.sp,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.goldRate916Only,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.hindMadurai(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: NachiyarColors.goldInk,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 0.6.h),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '₹${goldRate?.gdays ?? 0}/g',
                        maxLines: 1,
                        softWrap: false,
                        style: GoogleFonts.poppins(
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w700,
                          color: NachiyarColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
