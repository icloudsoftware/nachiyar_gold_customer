import 'package:bounce/bounce.dart';
import 'package:customer_gold_app/Screens/login.dart';
import 'package:customer_gold_app/controller/full_view_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class ProfileScreen extends HookConsumerWidget {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBackground = const Color(0xFF121212);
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        foregroundColor: Colors.white,
        title: Text(
          'Customer Profile',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 16.sp),
        ),
        backgroundColor: const Color(0xFF3338A0),
      ),
      body: Obx(() {
        if (profileController.isLoading.value) {
          return Center(
            child: Lottie.asset('animations/goldcoin.json', height: 20.h),
          );
        }

        if (profileController.profileviewData.isEmpty) {
          return Center(
            child: Text(
              "No profile data found",
              style: TextStyle(color: Colors.black),
            ),
          );
        }

        final profile = profileController.profileviewData.first;

        return SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              _buildProfileHeader(profile.name ?? '', profile.hpl, profile.dob),
              SizedBox(height: 3.h),

              // 3. Pass branchState.value down to the widget
              _buildDetailsCard(
                context,
                profile.pno ?? '',
                "${profile.address ?? ''}, ${profile.address1 ?? ''}, ${profile.address2 ?? ''}",
                profile.hpl ?? '',
                branchState.value == 'NACHIYAR GOLD FINANCE'
                    ? 'Sankarankovil'
                    : branchState.value,
              ),

              SizedBox(height: 4.h),
              Bounce(
                duration: const Duration(milliseconds: 300),
                onTap: () {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        title: Text(
                          'Confirm Logout',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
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
                              final prefs =
                                  await SharedPreferences.getInstance();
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
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3338A0).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'LOGOUT',
                    style: GoogleFonts.poppins(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfileHeader(String? name, String? Id, String? date) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F2A44).withOpacity(0.7),
            const Color(0xFF1CB5E0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryGold),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(4.w),
      child: Row(
        children: [
          Container(
            width: 25.w,
            height: 25.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primaryGold, width: 2),
              image: const DecorationImage(
                image: AssetImage('assets/images/profile.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name ?? 'N/A',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Customer ID: ${Id ?? 'N/A'}',
                  style: GoogleFonts.poppins(
                    color: Colors.grey[400],
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    String? phone,
    String? address,
    String? customerid,
    String branchName,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0F2A44).withOpacity(0.7),
            const Color(0xFF1CB5E0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryGold.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Contact Details',
                style: GoogleFonts.poppins(
                  color: primaryGold,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Branch',
                    style: GoogleFonts.poppins(
                      color: primaryGold,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    branchName,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildDetailRow(Icons.phone, 'Phone', phone ?? 'No phone no'),
          _buildDetailRow(Icons.home, 'Address', address ?? 'No Address'),
          _buildDetailRow(
            Icons.credit_card,
            'Customer ID',
            customerid ?? 'No customerid',
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: Row(
        children: [
          Icon(icon, color: primaryGold, size: 18.sp),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              value,
              softWrap: true,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
