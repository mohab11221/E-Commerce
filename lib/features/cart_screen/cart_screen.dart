import 'dart:convert';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/utils/service_locator.dart';
import 'package:ecommerce_app/core/utils/storage_helper.dart';
import 'package:ecommerce_app/core/widgets/primay_button_widget.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_state.dart';
import 'package:ecommerce_app/features/cart_screen/widget/cart_item_widget.dart';
import 'package:ecommerce_app/features/main_screen/widgets/title_price_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        centerTitle: true,
        backgroundColor: Colors.white,
        leading: Container(),
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state is CartLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            );
          }

          if (state is CartError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 48.sp, color: Colors.red[300]),
                  const HeightSpace(16),
                  Text(
                    state.message,
                    style: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.greyColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const HeightSpace(16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CartCubit>().loadUserCart(1);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      "Retry",
                      style: GoogleFonts.urbanist(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is CartEmpty || state is CartInitial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80.sp,
                    color: Colors.grey[300],
                  ),
                  const HeightSpace(16),
                  Text(
                    "Your cart is empty",
                    style: GoogleFonts.urbanist(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const HeightSpace(8),
                  Text(
                    "Add some products to get started",
                    style: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.greyColor,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is CartLoaded) {
            final products = state.products;
            final subTotal = state.subTotal;
            final vatRate = 0.16;
            final vat = subTotal * vatRate;
            final shippingFees = subTotal > 0 ? 10.0 : 0.0;
            final total = subTotal + vat + shippingFees;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HeightSpace(20),
                    ...products.map(
                      (product) => CartItemWidget(
                        product: product,
                        onIncrement: () {
                          context
                              .read<CartCubit>()
                              .updateQuantity(product.id, product.quantity + 1);
                        },
                        onDecrement: () {
                          context
                              .read<CartCubit>()
                              .updateQuantity(product.id, product.quantity - 1);
                        },
                        onDelete: () {
                          context.read<CartCubit>().removeProduct(product.id);
                        },
                      ),
                    ),
                    HeightSpace(20),
                    // Order Summary
                    Text(
                      "Order Summary",
                      style: GoogleFonts.urbanist(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blackColor,
                      ),
                    ),
                    const HeightSpace(16),
                    TitlePriceWidget(
                      title: "Sub Total",
                      price: "\$${subTotal.toStringAsFixed(2)}",
                    ),
                    TitlePriceWidget(
                      title: "VAT (16%)",
                      price: "\$${vat.toStringAsFixed(2)}",
                    ),
                    TitlePriceWidget(
                      title: "Shipping Fees",
                      price: "\$${shippingFees.toStringAsFixed(2)}",
                    ),
                    const HeightSpace(8),
                    Divider(color: Colors.grey.shade300),
                    const HeightSpace(8),
                    TotalPriceWidget(
                      title: "Total",
                      price: "\$${total.toStringAsFixed(2)}",
                    ),
                    const HeightSpace(20),
                    PrimayButtonWidget(
                      buttonText: "Go To Checkout",
                      icon: Icon(Icons.payment,
                          color: Colors.white, size: 16.sp),
                      onPress: () {
                        showDialog(
                          context: context,
                          builder: (dialogCtx) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            title: Text(
                              "Confirm Order",
                              style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
                            ),
                            content: Text(
                              "Are you sure you want to place this order for \$${total.toStringAsFixed(2)}?",
                              style: GoogleFonts.urbanist(fontSize: 14.sp),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogCtx),
                                child: Text(
                                  "Cancel",
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondaryColor,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(dialogCtx);
                                  _processCheckout(context, products, total);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                                child: Text(
                                  "Place Order",
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const HeightSpace(20),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Future<void> _processCheckout(BuildContext context, List<dynamic> products, double total) async {
    final storage = sl<StorageHelper>();
    final ordersJson = await storage.getValue('saved_orders');
    List<Map<String, dynamic>> orders = [];
    if (ordersJson != null && ordersJson.trim().isNotEmpty) {
      try {
        final List<dynamic> decoded = json.decode(ordersJson);
        orders = decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      } catch (_) {}
    }

    final orderId = "#ORD-${1000 + DateTime.now().second + DateTime.now().millisecond}";
    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final now = DateTime.now();
    final orderDate = "${months[now.month - 1]} ${now.day.toString().padLeft(2, '0')}, ${now.year}";

    final newOrder = {
      "id": orderId,
      "date": orderDate,
      "status": "Processing",
      "statusStep": 1,
      "total": total,
      "items": products.map((p) => {
        "title": p.title,
        "price": p.price,
        "qty": p.quantity,
        "image": p.thumbnail,
      }).toList(),
    };

    orders.insert(0, newOrder);
    await storage.saveValue('saved_orders', json.encode(orders));

    if (context.mounted) {
      context.read<CartCubit>().clearCart();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Order placed successfully! ID: $orderId",
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.primaryColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
