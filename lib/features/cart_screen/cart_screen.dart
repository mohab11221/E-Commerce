import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/core/widgets/primay_button_widget.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/cart_screen/cubit/cart_state.dart';
import 'package:ecommerce_app/features/cart_screen/widget/cart_item_widget.dart';
import 'package:ecommerce_app/features/main_screen/widgets/title_price_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CartError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48.sp, color: Colors.red),
                  const HeightSpace(16),
                  Text(
                    state.message,
                    style: AppStyles.subtitlesStyles,
                    textAlign: TextAlign.center,
                  ),
                  const HeightSpace(16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CartCubit>().loadUserCart(1);
                    },
                    child: const Text("Retry"),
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
                    style: AppStyles.black16w500Style.copyWith(
                      fontSize: 20.sp,
                    ),
                  ),
                  const HeightSpace(8),
                  Text(
                    "Add some products to get started",
                    style: AppStyles.grey12MediumStyle.copyWith(
                      fontSize: 14.sp,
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
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: SingleChildScrollView(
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
                    const HeightSpace(20),
                    Divider(),
                    const HeightSpace(20),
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
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Checkout coming soon!"),
                            backgroundColor: AppColors.primaryColor,
                            behavior: SnackBarBehavior.floating,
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
}
