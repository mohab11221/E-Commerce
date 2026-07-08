import 'package:ecommerce_app/core/routing/app_routes.dart';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/features/home_screen/cubit/home_cubit.dart';
import 'package:ecommerce_app/features/home_screen/cubit/home_state.dart';
import 'package:ecommerce_app/features/main_screen/widgets/category_item_widget.dart';
import 'package:ecommerce_app/core/widgets/custom_text_field.dart';
import 'package:ecommerce_app/features/main_screen/widgets/product_item_widget.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HeightSpace(24),
          SizedBox(
            width: 335.w,
            child: Text("Discover", style: AppStyles.primaryHeadLinesStyle),
          ),
          const HeightSpace(16),
          // Search bar
          Row(
            children: [
              CustomTextField(
                width: 270.w,
                hintText: "Search For Products",
                controller: _searchController,
                onFieldSubmitted: (query) {
                  context.read<HomeCubit>().searchProducts(query);
                },
                suffixIcon: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    final isSearching = state is HomeLoaded &&
                        state.searchQuery != null &&
                        state.searchQuery!.isNotEmpty;
                    if (isSearching) {
                      return IconButton(
                        icon: Icon(Icons.close,
                            color: Colors.grey, size: 20.sp),
                        onPressed: () {
                          _searchController.clear();
                          context.read<HomeCubit>().clearSearch();
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              const WidthSpace(8),
              GestureDetector(
                onTap: () {
                  final query = _searchController.text.trim();
                  context.read<HomeCubit>().searchProducts(query);
                  FocusScope.of(context).unfocus();
                },
                child: Container(
                  width: 56.w,
                  height: 56.h,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.search, color: Colors.white),
                ),
              ),
            ],
          ),
          const HeightSpace(16),
          // Categories
          BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (previous, current) => current is HomeLoaded,
            builder: (context, state) {
              if (state is HomeLoaded && state.categories.isNotEmpty) {
                final selectedCategory = state.selectedCategory;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          context.read<HomeCubit>().filterByCategory(null);
                        },
                        child: CategoryItemWidget(
                          categoryName: "All",
                          isSelected: selectedCategory == null &&
                              (state.searchQuery == null ||
                                  state.searchQuery!.isEmpty),
                        ),
                      ),
                      ...state.categories.map(
                        (category) => GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            context
                                .read<HomeCubit>()
                                .filterByCategory(category.slug);
                          },
                          child: CategoryItemWidget(
                            categoryName: category.name,
                            isSelected: selectedCategory == category.slug,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const HeightSpace(16),
          // Products grid with pull-to-refresh
          Expanded(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is HomeError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48.sp, color: Colors.red),
                        const HeightSpace(16),
                        Text(state.message,
                            style: AppStyles.subtitlesStyles,
                            textAlign: TextAlign.center),
                        const HeightSpace(16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<HomeCubit>().loadHomeData();
                          },
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  );
                }

                if (state is HomeLoaded) {
                  if (state.products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 48.sp, color: Colors.grey[400]),
                          const HeightSpace(16),
                          Text(
                            state.searchQuery != null
                                ? "No results for \"${state.searchQuery}\""
                                : "No products found",
                            style: AppStyles.subtitlesStyles,
                            textAlign: TextAlign.center,
                          ),
                          if (state.searchQuery != null) ...[
                            const HeightSpace(12),
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                context.read<HomeCubit>().clearSearch();
                              },
                              child: Text(
                                "Clear Search",
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primaryColor,
                    onRefresh: () async {
                      _searchController.clear();
                      await context.read<HomeCubit>().refreshHomeData();
                    },
                    child: GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8.sp,
                        crossAxisSpacing: 16.sp,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return ProductItemWidget(
                          title: product.title,
                          price: "\$${product.price.toStringAsFixed(2)}",
                          imageUrl: product.thumbnail,
                          onTap: () {
                            GoRouter.of(context).push(
                                '${AppRoutes.productScreen}/${product.id}');
                          },
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
