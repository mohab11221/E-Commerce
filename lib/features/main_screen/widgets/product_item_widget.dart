import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductItemWidget extends StatelessWidget {
  final String title;
  final String price;
  final String? imageUrl;
  final Function()? onTap;
  const ProductItemWidget({
    super.key,
    required this.title,
    required this.price,
    this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: imageUrl != null && imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    width: 150.w,
                    height: 150.h,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 150.w,
                      height: 150.h,
                      color: Colors.grey[200],
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.grey[400],
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 150.w,
                      height: 150.h,
                      color: Colors.grey[300],
                      child: Icon(Icons.broken_image, color: Colors.grey[500]),
                    ),
                  )
                : Container(width: 150.w, height: 150.h, color: Colors.grey),
          ),
          const HeightSpace(8),
          Text(
            title,
            style: AppStyles.black15BoldStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const HeightSpace(8),
          Text(
            price,
            style: AppStyles.grey12MediumStyle.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
