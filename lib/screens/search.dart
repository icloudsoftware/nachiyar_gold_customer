import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../provider/list_provider.dart';
import 'view_customer/full_view_cus.dart';

class Search extends ConsumerStatefulWidget {
  const Search({super.key});

  @override
  ConsumerState<Search> createState() => _SearchState();
}

class _SearchState extends ConsumerState<Search> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final loanAsync = ref.watch(viewLoanProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF3338A0),
        title: Text(
          'Search Loans',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
      body: Column(

        children: [
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextFormField(
                keyboardType: TextInputType.text,
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.grey,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                      : null,
                  hintText: "Search loan number",
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey,
                  ),
                  contentPadding:
                  EdgeInsets.symmetric(vertical: 1.8.h, horizontal: 4.w),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.grey.shade400,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),
          Expanded(
            child: loanAsync.when(
              data: (loans) {
                final query = _searchController.text.toLowerCase();

                final filteredLoans =
                    loans.where((loan) {
                      final loanNo = loan.hpl?.toLowerCase() ?? '';
                      // final name = loan.name?.toLowerCase() ?? ''; // if name exists

                      return loanNo.contains(query);
                    }).toList();

                if (filteredLoans.isEmpty) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child:Lottie.asset(
                          'animations/Empty.json',
                          height: 25.h,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'No loans found',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  );
                }

                return SizedBox(
                  width: 95.w,
                  child: ListView.builder(
                    itemCount: filteredLoans.length,
                    itemBuilder: (context, index) {
                      final loan = filteredLoans[index];

                      return GestureDetector(
                        onTap: () async{
                          final prefs = await SharedPreferences.getInstance();
                          var mfin = prefs.getString('Mfin');
                          var pno = prefs.getString('Mobile');
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CustomerFullView(
                                hpl: loan.hpl,
                                mfin: mfin,
                                pno: pno,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 3.w),
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF0F2A44).withOpacity(0.7),
                                const Color(0xFF1CB5E0),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black54,
                                blurRadius: 3,
                                offset: Offset(2, 2),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Row(
                                children: [
                                  _buildDetailChip('Loan No: ${loan.hpl}'),
                                  SizedBox(width: 2.w),
                                  _buildDetailChip(
                                    'Type: ${loan.color ?? 'N/A'}',
                                  ),
                                  const Spacer(),
                                  _buildStatusBadge(loan.status ?? ''),
                                ],
                              ),

                              SizedBox(height: 2.h),

                              /// 🔹 Bottom Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Amount : ₹ ${loan.hpamount}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Int : ${loan.inter} %',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => Center(
                child: Lottie.asset('animations/goldcoin.json', height: 20.h),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildStatusBadge(String status) {
    final normalizedStatus = status.trim().toLowerCase();

    Color badgeColor;
    switch (normalizedStatus) {
      case 'active':
        badgeColor = Colors.green;
        break;
      case 'closed':
        badgeColor = Colors.red;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      width: 15.w,
      height: 7.w,
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: Text(
        status,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  Widget _buildDetailChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: const Color(0xFF333333).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13.sp,
          color: Colors.white,
        ),
      ),
    );
  }

}
