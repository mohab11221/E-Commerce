import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/core/widgets/primay_button_widget.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/product_screen/cubit/product_cubit.dart';
import 'package:ecommerce_app/features/product_screen/cubit/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48.sp, color: Colors.red),
                  const HeightSpace(16),
                  Text(state.message,
                      style: AppStyles.subtitlesStyles,
                      textAlign: TextAlign.center),
                  const HeightSpace(16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Go Back"),
                  ),
                ],
              ),
            );
          }

          if (state is ProductLoaded) {
            final product = state.product;
            final discountedPrice =
                product.price * (1 - product.discountPercentage / 100);

            return Stack(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HeightSpace(20),
                        // Image carousel
                        _buildImageCarousel(product.images.isNotEmpty
                            ? product.images
                            : [product.thumbnail]),
                        const HeightSpace(16),
                        // Title
                        Text(
                          product.title,
                          style: AppStyles.black16w500Style
                              .copyWith(fontSize: 24.sp),
                        ),
                        const HeightSpace(8),
                        // Brand
                        if (product.brand != null)
                          Text(
                            product.brand!,
                            style: AppStyles.grey12MediumStyle.copyWith(
                              fontSize: 14.sp,
                            ),
                          ),
                        const HeightSpace(8),
                        // Rating row
                        Row(
                          children: [
                            Icon(Icons.star,
                                color: Colors.orange, size: 18.sp),
                            const WidthSpace(4),
                            Text(
                              "${product.rating}/5",
                              style: AppStyles.black15BoldStyle.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const WidthSpace(4),
                            Text(
                              "(${product.reviews.length} Reviews)",
                              style: AppStyles.grey12MediumStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                              ),
                            ),
                          ],
                        ),
                        const HeightSpace(8),
                        // Price with discount
                        Row(
                          children: [
                            Text(
                              "\$${discountedPrice.toStringAsFixed(2)}",
                              style: AppStyles.black16w500Style.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                            ),
                            const WidthSpace(8),
                            if (product.discountPercentage > 0) ...[
                              Text(
                                "\$${product.price.toStringAsFixed(2)}",
                                style: AppStyles.grey12MediumStyle.copyWith(
                                  fontSize: 16.sp,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const WidthSpace(8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text(
                                  "-${product.discountPercentage.toStringAsFixed(0)}%",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const HeightSpace(16),
                        // Description
                        Text(
                          "Description",
                          style: AppStyles.black15BoldStyle,
                        ),
                        const HeightSpace(8),
                        Text(
                          product.description,
                          style: AppStyles.grey12MediumStyle.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        const HeightSpace(16),
                        // Product info chips
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          children: [
                            if (product.availabilityStatus != null)
                              _buildInfoChip(
                                Icons.inventory_2_outlined,
                                product.availabilityStatus!,
                              ),
                            if (product.shippingInformation != null)
                              _buildInfoChip(
                                Icons.local_shipping_outlined,
                                product.shippingInformation!,
                              ),
                            if (product.returnPolicy != null)
                              _buildInfoChip(
                                Icons.assignment_return_outlined,
                                product.returnPolicy!,
                              ),
                            if (product.warrantyInformation != null)
                              _buildInfoChip(
                                Icons.verified_user_outlined,
                                product.warrantyInformation!,
                              ),
                          ],
                        ),
                        const HeightSpace(24),
                        // Reviews section
                        if (product.reviews.isNotEmpty) ...[
                          Text(
                            "Reviews (${product.reviews.length})",
                            style: AppStyles.black15BoldStyle,
                          ),
                          const HeightSpace(12),
                          ...product.reviews.map((review) => _buildReviewItem(
                                review.reviewerName,
                                review.rating,
                                review.comment,
                              )),
                        ],
                        const HeightSpace(150),
                      ],
                    ),
                  ),
                ),
                // Bottom bar
                Positioned(
                  bottom: 0,
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      children: [
                        Divider(),
                        HeightSpace(10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Price",
                                  style: AppStyles.grey12MediumStyle.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                                HeightSpace(4),
                                Text(
                                  "\$${discountedPrice.toStringAsFixed(2)}",
                                  style: AppStyles.black16w500Style.copyWith(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const WidthSpace(16),
                            PrimayButtonWidget(
                              width: MediaQuery.of(context).size.width * 0.5,
                              buttonText: "Add To Cart",
                              icon: Icon(
                                Icons.shopping_cart,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                              onPress: () {
                                context
                                    .read<CartCubit>()
                                    .addToCart(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "${product.title} added to cart"),
                                    duration:
                                        const Duration(seconds: 2),
                                    backgroundColor:
                                        AppColors.primaryColor,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const HeightSpace(8),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildImageCarousel(List<String> images) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 300.h,
          child: PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() => _currentImageIndex = index);
            },
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image,
                        color: Colors.grey[500], size: 48.sp),
                  ),
                ),
              );
            },
          ),
        ),
        if (images.length > 1) ...[
          const HeightSpace(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                width: _currentImageIndex == index ? 24.w : 8.w,
                height: 8.h,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index
                      ? AppColors.primaryColor
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.sp, color: AppColors.primaryColor),
          WidthSpace(6),
          Text(
            label,
            style: AppStyles.grey12MediumStyle.copyWith(
              fontSize: 12.sp,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String name, int rating, String comment) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: AppStyles.black15BoldStyle.copyWith(fontSize: 14.sp),
              ),
              Row(
                children: List.generate(
                  5,
                  (index) => Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 16.sp,
                  ),
                ),
              ),
            ],
          ),
          const HeightSpace(8),
          Text(
            comment,
            style: AppStyles.grey12MediumStyle.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
