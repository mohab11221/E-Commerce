import 'package:ecommerce_app/core/routing/app_routes.dart';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/widgets/custom_text_field.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedCategory = "All";

  final List<Map<String, String>> _allFaqs = [
    {
      "category": "Payment",
      "question": "What payment methods are accepted?",
      "answer": "We accept Visa, MasterCard, PayPal, and Apple Pay. All transactions are securely processed."
    },
    {
      "category": "Payment",
      "question": "Is cash on delivery available?",
      "answer": "Yes, Cash on Delivery (COD) is available for select regions and order values under \$500."
    },
    {
      "category": "Shipping",
      "question": "How long does shipping take?",
      "answer": "Standard shipping typically takes 3 to 5 business days. Express shipping takes 1 to 2 business days."
    },
    {
      "category": "Shipping",
      "question": "How can I track my order?",
      "answer": "Once shipped, you will receive a tracking link via email or SMS. You can also view it in My Orders."
    },
    {
      "category": "Refunds",
      "question": "What is the return policy?",
      "answer": "You can return any unused item in its original packaging within 30 days of purchase for a full refund."
    },
    {
      "category": "Refunds",
      "question": "How long do refunds take?",
      "answer": "Once we inspect your returned item, refunds are processed back to your original payment method in 5-7 business days."
    },
    {
      "category": "Account",
      "question": "How do I update my profile details?",
      "answer": "Go to Account -> My Details to modify your personal information and save your changes."
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    return _allFaqs.where((faq) {
      final matchesCategory = _selectedCategory == "All" || faq["category"] == _selectedCategory;
      final matchesSearch = faq["question"]!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          faq["answer"]!.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'FAQ',
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.blackColor),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Divider(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                children: [
                  // Search Bar
                  CustomTextField(
                    controller: _searchController,
                    hintText: "Search questions...",
                    width: double.infinity,
                    suffixIcon: Icon(Icons.search, color: AppColors.greyColor),
                    onFieldSubmitted: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                  ),
                  const HeightSpace(16),
                  // Category Chips Selector
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ["All", "Payment", "Shipping", "Refunds", "Account"].map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: ChoiceChip(
                            label: Text(
                              cat,
                              style: GoogleFonts.urbanist(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppColors.secondaryColor,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.primaryColor,
                            backgroundColor: const Color(0xffF7F8F9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              side: BorderSide(
                                color: isSelected ? AppColors.primaryColor : const Color(0xffE8ECF4),
                              ),
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedCategory = cat;
                                });
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            
            // FAQs List
            Expanded(
              child: _filteredFaqs.isEmpty
                  ? Center(
                      child: Text(
                        "No results found",
                        style: GoogleFonts.urbanist(
                          fontSize: 16.sp,
                          color: AppColors.greyColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      itemCount: _filteredFaqs.length,
                      itemBuilder: (context, index) {
                        final faq = _filteredFaqs[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: 12.h),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                            side: BorderSide(color: Colors.grey[200]!, width: 1),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              title: Text(
                                faq["question"]!,
                                style: GoogleFonts.urbanist(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                  color: AppColors.blackColor,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
                                  child: Text(
                                    faq["answer"]!,
                                    style: GoogleFonts.urbanist(
                                      fontSize: 13.sp,
                                      color: AppColors.secondaryColor,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Still need help?
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -4),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Still have questions?",
                          style: GoogleFonts.urbanist(
                            fontWeight: FontWeight.bold,
                            fontSize: 15.sp,
                            color: AppColors.blackColor,
                          ),
                        ),
                        Text(
                          "Our team is here to support you 24/7.",
                          style: GoogleFonts.urbanist(
                            fontSize: 12.sp,
                            color: AppColors.greyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.pushNamed(AppRoutes.helpCenterScreen);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    ),
                    child: Text(
                      "Contact Us",
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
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
