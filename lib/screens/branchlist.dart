import 'package:customer_gold_app/Model/areaModel.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:customer_gold_app/l10n/app_localizations.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:customer_gold_app/widgets/gold_animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class BranchListScreen extends ConsumerStatefulWidget {
  const BranchListScreen({super.key});

  @override
  ConsumerState<BranchListScreen> createState() => _BranchListScreenState();
}

class _BranchListScreenState extends ConsumerState<BranchListScreen> {
  final FullViewController profileController = Get.find();
  final Set<int> _expandedIndices = <int>{};

  final Color primaryGold = NachiyarColors.gold;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    final prefs = await SharedPreferences.getInstance();

    await profileController.profileFullView(
      hpl: prefs.getString('Hpl'),
      mfin: prefs.getString('Mfin'),
      pno: prefs.getString('Mobile'),
    );

    await profileController.areaList(); // 👈 directly load branches
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(ref.watch(languageProvider));
    return Scaffold(
      appBar: NachiyarTheme.appBar(
        title: s.branchList,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 3.w),
            child: const Center(child: LanguageTogglePill(compact: true)),
          ),
        ],
      ),
      backgroundColor: NachiyarColors.paper,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.pageBackground,
        ),
        child: Obx(() {
          if (profileController.isLoading.value) {
            return const Center(child: NachiyarGoldLoader());
          }

          // 🔹 'TEST' என்று பெயர் கொண்ட கிளைகளை மட்டும் Filter செய்து நீக்குகிறது
          final branches = profileController.branchList.where((branch) {
            final name2 = (branch.name2 ?? '').toUpperCase();
            final name = (branch.name ?? '').toUpperCase();
            return !name2.contains('TEST') && !name.contains('TEST');
          }).toList();

          if (branches.isEmpty) {
            return Center(
              child: Text(
                s.noBranchesFound,
                style: GoogleFonts.hindMadurai(
                  color: NachiyarColors.inkMuted,
                  fontSize: 14.5.sp,
                ),
              ),
            );
          }

          branches.sort((a, b) {
            final pA = FullViewController.getBranchPriority(a);
            final pB = FullViewController.getBranchPriority(b);
            if (pA != pB) return pA.compareTo(pB);
            return (a.name2 ?? a.name ?? '')
                .compareTo(b.name2 ?? b.name ?? '');
          });

          return ListView.builder(
            padding: EdgeInsets.all(3.5.w),
            itemCount: branches.length,
            itemBuilder: (context, index) {
              final branch = branches[index];
              final isExpanded = _expandedIndices.contains(index);

              final Gradient badgeGradient =
                  index % 3 == 0
                      ? NachiyarGradients.royalHero
                      : (index % 3 == 1
                          ? NachiyarGradients.magentaAccent
                          : NachiyarGradients.goldButton);
              final Color badgeIconColor =
                  index % 3 == 2 ? NachiyarColors.ink : NachiyarColors.goldCard;

              return GoldEntrance(
                delay: Duration(milliseconds: (index * 55).clamp(0, 240)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  margin: EdgeInsets.symmetric(vertical: 0.9.h),
                  decoration: BoxDecoration(
                    gradient:
                        isExpanded
                            ? NachiyarGradients.royalHero
                            : const LinearGradient(
                              colors: [Colors.white, NachiyarColors.cream],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color:
                          isExpanded
                              ? NachiyarColors.gold
                              : NachiyarColors.goldBorder,
                      width: isExpanded ? 1.7 : 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isExpanded
                                ? NachiyarColors.royalDeep
                                : NachiyarColors.goldDeep)
                            .withValues(alpha: isExpanded ? 0.28 : 0.12),
                        blurRadius: isExpanded ? 18 : 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.5),
                    child: Column(
                      children: [
                        Container(
                          height: 4,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient:
                                isExpanded
                                    ? NachiyarGradients.goldHeader
                                    : (index % 2 == 0
                                        ? NachiyarGradients.goldHeader
                                        : NachiyarGradients.magentaAccent),
                          ),
                        ),
                        Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            initiallyExpanded: isExpanded,
                            onExpansionChanged: (expanded) {
                              setState(() {
                                if (expanded) {
                                  _expandedIndices.add(index);
                                } else {
                                  _expandedIndices.remove(index);
                                }
                              });
                            },
                            collapsedIconColor: NachiyarColors.royalDeep,
                            iconColor: NachiyarColors.goldBright,
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient:
                                    isExpanded
                                        ? NachiyarGradients.goldButton
                                        : badgeGradient,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      isExpanded
                                          ? NachiyarColors.goldCream
                                          : NachiyarColors.goldBorder
                                              .withValues(alpha: 0.6),
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                Icons.account_balance_rounded,
                                color:
                                    isExpanded
                                        ? NachiyarColors.ink
                                        : badgeIconColor,
                                size: 18,
                              ),
                            ),
                            tilePadding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 0.8.h,
                            ),
                            childrenPadding: EdgeInsets.zero,
                            title: Text(
                              branch.name2 ?? "No Name",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.marcellus(
                                color:
                                    isExpanded
                                        ? NachiyarColors.goldCard
                                        : NachiyarColors.royalDeep,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.fromLTRB(
                                  4.w,
                                  1.4.h,
                                  4.w,
                                  1.8.h,
                                ),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFFFF8DC),
                                      NachiyarColors.goldCream,
                                      Color(0xFFFBD874),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border(
                                    top: BorderSide(
                                      color: NachiyarColors.gold,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        final formattedAddress = _formatAddress(
                                          branch,
                                        );
                                        return _buildBranchDetailRow(
                                          Icons.location_on_rounded,
                                          formattedAddress.isNotEmpty
                                              ? formattedAddress
                                              : s.noAddressDetails,
                                        );
                                      },
                                    ),
                                    if ((branch.pno ?? '').trim().isNotEmpty) ...[
                                      SizedBox(height: 0.4.h),
                                      _buildBranchDetailRow(
                                        Icons.phone_rounded,
                                        branch.pno!.trim(),
                                        isPhone: true,
                                      ),
                                    ],
                                  ],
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
            },
          );
        }),
      ),
    );
  }

  String _formatAddress(FinanceModel branch) {
    final rawParts = [
      branch.addr,
      branch.addr1,
      branch.addr2,
    ];

    final cleanedList = [];
    for (int i = 0; i < rawParts.length; i++) {
      final raw = rawParts[i];
      if (raw == null) continue;
      var text = raw.trim();
      if (text.isEmpty) continue;

      // Replace multiple spaces with single space
      text = text.replaceAll(RegExp(r'\s+'), ' ');

      // Normalize comma spacing
      text = text.replaceAll(RegExp(r'\s*,\s*'), ', ');

      // Normalize hyphen spacing before pincode (e.g. மாவட்டம்-627756 -> மாவட்டம் - 627756)
      text = text.replaceAllMapped(
        RegExp(r'(\S)-(\d{5,6})'),
        (m) => '\({m[1]} -\){m[2]}',
      );

      // Clean trailing punctuation or spaces
      text = text.replaceAll(RegExp(r'[\s,-]+$'), '').trim();

      if (text.isNotEmpty) {
        cleanedList.add(text);
      }
    }

    if (cleanedList.isEmpty) return '';

    final buffer = StringBuffer();
    for (int i = 0; i < cleanedList.length; i++) {
      buffer.write(cleanedList[i]);
      if (i < cleanedList.length - 1) {
        buffer.writeln(',');
      } else {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }

  Widget _buildBranchDetailRow(
    IconData icon,
    String value, {
    bool isPhone = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient:
                  isPhone
                      ? NachiyarGradients.magentaAccent
                      : NachiyarGradients.royalHero,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isPhone
                          ? NachiyarColors.magenta
                          : NachiyarColors.royalDeep)
                      .withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: NachiyarColors.goldCard, size: 14.sp),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: isPhone ? 4.0 : 3.0),
              child:
                  isPhone
                      ? Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 3.w,
                              vertical: 0.45.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: NachiyarColors.magentaLine,
                              ),
                            ),
                            child: Text(
                              value,
                              style: GoogleFonts.poppins(
                                color: NachiyarColors.magentaDeep,
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                      )
                      : Text(
                        value,
                        softWrap: true,
                        style: GoogleFonts.hindMadurai(
                          color: NachiyarColors.ink,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}