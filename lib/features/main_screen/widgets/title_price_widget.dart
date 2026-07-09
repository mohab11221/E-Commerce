import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class TitlePriceWidget extends StatelessWidget {
  final String title;
  final String price;
  const TitlePriceWidget({super.key, required this.title, required this.price});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.w500,
              fontSize: 15.sp,
              color: AppColors.greyColor,
            ),
          ),
          const Spacer(),
          Text(
            price,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
              color: AppColors.blackColor,
            ),
          ),
        ],
      ),
    );
  }
}

class TotalPriceWidget extends StatelessWidget {
  final String title;
  final String price;
  const TotalPriceWidget({super.key, required this.title, required this.price});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              fontSize: 17.sp,
              color: AppColors.blackColor,
            ),
          ),
          const Spacer(),
          Text(
            price,
            style: GoogleFonts.urbanist(
              fontWeight: FontWeight.bold,
              fontSize: 17.sp,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
