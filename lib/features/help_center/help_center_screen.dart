import 'package:ecommerce_app/core/routing/app_routes.dart';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@ecommerceapp.com',
      queryParameters: {
        'subject': 'Support Request - User App',
      },
    );
    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      }
    } catch (_) {
      // Fallback if launcher fails
    }
  }

  Future<void> _launchPhone() async {
    final Uri phoneLaunchUri = Uri(
      scheme: 'tel',
      path: '+1234567890',
    );
    try {
      if (await canLaunchUrl(phoneLaunchUri)) {
        await launchUrl(phoneLaunchUri);
      }
    } catch (_) {
      // Fallback if launcher fails
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Help Center',
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.blackColor),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "How can we help you?",
                    style: GoogleFonts.urbanist(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const HeightSpace(8),
                  Text(
                    "Reach out to our customer support team through any of the channels below.",
                    style: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.secondaryColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                children: [
                  // Email Support Card
                  _buildSupportCard(
                    context: context,
                    icon: Icons.email_outlined,
                    title: "Email Support",
                    subtitle: "Get a reply within 24 hours",
                    actionText: "support@ecommerceapp.com",
                    onTap: _launchEmail,
                  ),
                  const HeightSpace(16),
                  
                  // Call Center Card
                  _buildSupportCard(
                    context: context,
                    icon: Icons.phone_outlined,
                    title: "Call Support",
                    subtitle: "Talk to our team now",
                    actionText: "+1 (234) 567-890",
                    onTap: _launchPhone,
                  ),
                  const HeightSpace(16),

                  // FAQ Card
                  _buildSupportCard(
                    context: context,
                    icon: Icons.question_answer_outlined,
                    title: "Frequently Asked Questions",
                    subtitle: "Browse list of common issues",
                    actionText: "Open FAQ Screen",
                    onTap: () {
                      context.pushNamed(AppRoutes.faqScreen);
                    },
                  ),
                ],
              ),
            ),

            // Footer
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Center(
                child: Text(
                  "Support hours: Mon - Fri, 9 AM - 6 PM",
                  style: GoogleFonts.urbanist(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[200]!, width: 1.w),
          color: Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.primaryColor,
                size: 26.sp,
              ),
            ),
            const WidthSpace(20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.urbanist(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const HeightSpace(4),
                  Text(
                    subtitle,
                    style: GoogleFonts.urbanist(
                      fontSize: 12.sp,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  const HeightSpace(8),
                  Text(
                    actionText,
                    style: GoogleFonts.urbanist(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.greyColor,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }
}
