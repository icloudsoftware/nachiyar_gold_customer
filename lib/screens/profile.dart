import 'package:bounce/bounce.dart';
import 'package:customer_gold_app/Screens/login.dart';
import 'package:customer_gold_app/controller/dash_controller.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:customer_gold_app/controller/login_controller.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class ProfileScreen extends HookConsumerWidget {
  final Color primaryGold = NachiyarColors.goldVibrant;
  final Color darkBackground = NachiyarColors.navyDeep;
  final FullViewController profileController = Get.find<FullViewController>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Declare state for the branch using useValueNotifier / useState
    final branchState = useState<String>('Loading...');

    // 2. Combine data fetching inside a single top-level useEffect
    useEffect(() {
      Future<void> fetchData() async {
        final prefs = await SharedPreferences.getInstance();

        // Retrieve branch from SharedPreferences key 'Mfin'
        final branchVal = prefs.getString('Mfin') ?? 'No Branch';
        branchState.value = branchVal;

        // Retrieve profile details
        await profileController.profileFullView(
          hpl: prefs.getString('Hpl'),
          mfin: prefs.getString('Mfin'),
          pno: prefs.getString('Mobile'),
        );
      }

      fetchData();
      return null;
    }, const []);

    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: NachiyarColors.paper,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: Obx(() {
          if (profileController.isLoading.value) {
            return Column(
              children: [
                _buildTopBarOnly(context, topInset),
                const Expanded(child: Center(child: NachiyarGoldLoader())),
              ],
            );
          }

          if (profileController.profileviewData.isEmpty) {
            return Column(
              children: [
                _buildTopBarOnly(context, topInset),
                Expanded(
                  child: Center(
                    child: Text(
                      "No profile data found",
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.inkMuted,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final profile = profileController.profileviewData.first;
          final resolvedBranch =
              branchState.value == 'NACHIYAR GOLD FINANCE'
                  ? 'Sankarankovil'
                  : branchState.value;

          return SingleChildScrollView(
            child: Column(
              children: [
                /// Seamless Curved Royal Sapphire Profile Hero
                _buildProfileHero(
                  context,
                  topInset,
                  profile.name ?? '',
                  profile.hpl,
                  resolvedBranch,
                ),

                /// Floating Modern Contact Details Card + Logout
                Transform.translate(
                  offset: Offset(0, -3.2.h),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.5.w),
                    child: Column(
                      children: [
                        GoldEntrance(
                          delay: const Duration(milliseconds: 90),
                          child: _buildDetailsCard(
                            context,
                            profile.pno ?? '',
                            _formatAddressLines([
                              profile.address,
                              profile.address1,
                              profile.address2,
                            ]),
                            profile.hpl ?? '',
                            resolvedBranch,
                          ),
                        ),

                        SizedBox(height: 3.h),
                        GoldEntrance(
                          delay: const Duration(milliseconds: 180),
                          child: Bounce(
                          duration: const Duration(milliseconds: 300),
                          onTap: () {
                            showDialog(
                              context: context,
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
                                    'Confirm Logout',
                                    style: GoogleFonts.marcellus(
                                      fontWeight: FontWeight.bold,
                                      color: NachiyarColors.royalDeep,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to logout?',
                                    style: GoogleFonts.hindMadurai(
                                      color: NachiyarColors.inkMuted,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(
                                        'Cancel',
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
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final prefs =
                                            await SharedPreferences.getInstance();
                                        await prefs.clear();
                                        ref.read(dashProvider.notifier).state =
                                            null;
                                        ref.read(dashProvider2.notifier).state =
                                            [];
                                        ref.read(userProvider.notifier).state =
                                            null;
                                        profileController.clearSessionData();

                                        if (context.mounted) {
                                          Navigator.pop(context);
                                          Navigator.pushAndRemoveUntil(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => Login(),
                                            ),
                                            (route) => false,
                                          );
                                        }
                                      },
                                      child: Text(
                                        'Logout',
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
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 1.7.h),
                            decoration: BoxDecoration(
                              gradient: NachiyarGradients.magentaAccent,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: NachiyarColors.magenta.withValues(
                                    alpha: 0.32,
                                  ),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                SizedBox(width: 2.2.w),
                                Text(
                                  'LOGOUT',
                                  style: GoogleFonts.hindMadurai(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15.sp,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ),
                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTopBarOnly(BuildContext context, double topInset) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(2.w, topInset + 1.h, 4.w, 1.4.h),
      decoration: const BoxDecoration(
        gradient: NachiyarGradients.navyChrome,
        border: Border(
          bottom: BorderSide(color: NachiyarColors.gold, width: 2.5),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: NachiyarColors.goldCard,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Customer Profile',
            style: GoogleFonts.marcellus(
              color: NachiyarColors.goldCard,
              fontSize: 16.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHero(
    BuildContext context,
    double topInset,
    String? name,
    String? id,
    String branchName,
  ) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(4.w, topInset + 1.h, 4.w, 6.h),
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
              bottom: Radius.circular(32),
            ),
            border: const Border(
              bottom: BorderSide(color: NachiyarColors.gold, width: 2.5),
            ),
            boxShadow: [
              BoxShadow(
                color: NachiyarColors.navyDeep.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              /// Integrated Top Navigation Row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: NachiyarColors.goldCard.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: NachiyarColors.goldCard,
                        size: 20,
                      ),
                    ),
                  ),
                  SizedBox(width: 3.5.w),
                  Text(
                    'Customer Profile',
                    style: GoogleFonts.marcellus(
                      color: NachiyarColors.goldCard,
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.2.h),

              /// Centered Gold-Ringed Avatar with Breathing Gold Halo
              GoldAuraPulse(
                padding: EdgeInsets.all(2.w),
                glowOpacity: 0.34,
                child: Container(
                  padding: const EdgeInsets.all(3.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: NachiyarGradients.goldButton,
                    boxShadow: [
                      BoxShadow(
                        color: NachiyarColors.gold.withValues(alpha: 0.45),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Container(
                    width: 23.w,
                    height: 23.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage('assets/images/profile.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 1.6.h),

              /// Customer Name
              Text(
                name != null && name.isNotEmpty ? name : 'N/A',
                textAlign: TextAlign.center,
                style: GoogleFonts.marcellus(
                  color: Colors.white,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                ),
              ),

              SizedBox(height: 1.2.h),

              /// Customer ID & Branch Pills
              Wrap(
                spacing: 2.2.w,
                runSpacing: 0.8.h,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.2.w,
                      vertical: 0.55.h,
                    ),
                    decoration: BoxDecoration(
                      color: NachiyarColors.gold.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: NachiyarColors.goldCard.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      'Customer ID: ${id ?? 'N/A'}',
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.goldCard,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.2.w,
                      vertical: 0.55.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: NachiyarColors.goldBright,
                          size: 14,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          branchName,
                          style: GoogleFonts.hindMadurai(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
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
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            child: FloatingGoldParticles(count: 16, maxOpacity: 0.60),
          ),
        ),
        Positioned(
          top: -20,
          right: -25,
          child: IgnorePointer(
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: NachiyarColors.goldBright.withValues(alpha: 0.08),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<String> _formatAddressLines(List<String?> rawParts) {
    final List<String> lines = [];
    for (final raw in rawParts) {
      if (raw == null) continue;
      for (final segment in raw.split(RegExp(r'[,\n]+'))) {
        final cleaned = segment.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (cleaned.isNotEmpty) {
          lines.add(cleaned);
        }
      }
    }
    return lines;
  }

  Widget _buildDetailsCard(
    BuildContext context,
    String? phone,
    List<String> addressLines,
    String? customerid,
    String branchName,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: NachiyarColors.goldBorder, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: NachiyarColors.royalDeep.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Radiant Gold Accent Bar
            Container(
              height: 4.5,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: NachiyarGradients.goldHeader,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(4.5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 2.4.h,
                            decoration: BoxDecoration(
                              gradient: NachiyarGradients.magentaAccent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          SizedBox(width: 2.2.w),
                          Text(
                            'Contact Details',
                            style: GoogleFonts.marcellus(
                              color: NachiyarColors.royalDeep,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.w,
                          vertical: 0.6.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: NachiyarGradients.goldPanel,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: NachiyarColors.goldDeep.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Branch',
                              style: GoogleFonts.hindMadurai(
                                color: NachiyarColors.goldInk,
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              branchName,
                              style: GoogleFonts.hindMadurai(
                                color: NachiyarColors.ink,
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.8.h),
                  const Divider(color: NachiyarColors.line, height: 1),
                  SizedBox(height: 0.6.h),
                  _buildDetailRow(
                    Icons.phone_rounded,
                    'Phone',
                    phone ?? 'No phone no',
                    iconBg: const Color(0xFFEFF6FF),
                    iconBorder: const Color(0xFFBFDBFE),
                    iconColor: NachiyarColors.royalMid,
                  ),
                  const Divider(color: NachiyarColors.paperMist, height: 1),
                  _buildAddressRow(Icons.home_rounded, addressLines),
                  const Divider(color: NachiyarColors.paperMist, height: 1),
                  _buildDetailRow(
                    Icons.credit_card_rounded,
                    'Customer ID',
                    customerid ?? 'No customerid',
                    iconBg: NachiyarColors.magentaTint,
                    iconBorder: NachiyarColors.magentaLine,
                    iconColor: NachiyarColors.magenta,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressRow(IconData icon, List<String> addressLines) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NachiyarColors.cream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: NachiyarColors.goldBorder),
            ),
            child: Icon(icon, color: NachiyarColors.goldText, size: 18.sp),
          ),
          SizedBox(width: 3.5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Address',
                  style: GoogleFonts.hindMadurai(
                    color: NachiyarColors.inkMuted,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.4.h),
                addressLines.isEmpty
                    ? Text(
                      'No Address',
                      style: GoogleFonts.hindMadurai(
                        color: NachiyarColors.ink,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:
                          addressLines.asMap().entries.map((entry) {
                            final isLast =
                                entry.key == addressLines.length - 1;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: isLast ? 0 : 0.45.h,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 7,
                                      right: 8,
                                    ),
                                    child: Container(
                                      width: 5.5,
                                      height: 5.5,
                                      decoration: const BoxDecoration(
                                        color: NachiyarColors.gold,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      softWrap: true,
                                      style: GoogleFonts.hindMadurai(
                                        color: NachiyarColors.ink,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    required Color iconBg,
    required Color iconBorder,
    required Color iconColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.6.h),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: iconBorder),
            ),
            child: Icon(icon, color: iconColor, size: 18.sp),
          ),
          SizedBox(width: 3.5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.hindMadurai(
                    color: NachiyarColors.inkMuted,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.2.h),
                Text(
                  value,
                  softWrap: true,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hindMadurai(
                    color: NachiyarColors.ink,
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
