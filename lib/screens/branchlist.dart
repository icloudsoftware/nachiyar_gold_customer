import 'package:customer_gold_app/Model/areaModel.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class BranchListScreen extends StatefulWidget {
  const BranchListScreen({super.key});

  @override
  State createState() => _BranchListScreenState();
}

class _BranchListScreenState extends State {
  final FullViewController profileController = Get.find();

  final Color primaryGold = const Color(0xFFD4AF37);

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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Branch List",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF3338A0),
      ),
      backgroundColor: Colors.white,
      body: Obx(() {
        if (profileController.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: primaryGold));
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
              "No Branches Found",
              style: GoogleFonts.poppins(
                color: Colors.black54,
                fontSize: 14.sp,
              ),
            ),
          );
        }

        branches.sort((a, b) {
          final pA = FullViewController.getBranchPriority(a);
          final pB = FullViewController.getBranchPriority(b);
          if (pA != pB) return pA.compareTo(pB);
          return (a.name2 ?? a.name ?? '').compareTo(b.name2 ?? b.name ?? '');
        });

        return ListView.builder(
          padding: EdgeInsets.all(3.w),
          itemCount: branches.length,
          itemBuilder: (context, index) {
            final branch = branches[index];

            return Card(
              color: const Color(0xFF1CB5E0),
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 1.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  collapsedIconColor: const Color(0xFF0F2A44),
                  iconColor: const Color(0xFF0F2A44),
                  tilePadding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 1.h,
                  ),
                  childrenPadding: EdgeInsets.only(
                    left: 4.w,
                    right: 4.w,
                    bottom: 1.5.h,
                  ),
                  title: Text(
                    branch.name2 ?? "No Name",
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                  children: [
                    const Divider(
                      color: Color(0x200F2A44),
                      height: 1,
                      thickness: 1,
                    ),
                    SizedBox(height: 1.h),
                    Builder(
                      builder: (context) {
                        final formattedAddress = _formatAddress(branch);
                        return _buildBranchDetailRow(
                          Icons.location_on,
                          formattedAddress.isNotEmpty
                              ? formattedAddress
                              : 'No address details available',
                        );
                      },
                    ),
                    if ((branch.pno ?? '').trim().isNotEmpty)
                      _buildBranchDetailRow(Icons.phone, branch.pno!.trim()),
                  ],
                ),
              ),
            );
          },
        );
      }),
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

  Widget _buildBranchDetailRow(IconData icon, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF0F2A44).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0F2A44), size: 13.sp),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3.0),
              child: Text(
                value,
                softWrap: true,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF0F2A44),
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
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