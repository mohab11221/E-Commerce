import 'dart:convert';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/core/utils/service_locator.dart';
import 'package:ecommerce_app/core/utils/storage_helper.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _allOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final storage = sl<StorageHelper>();
    final ordersJson = await storage.getValue('saved_orders');

    if (ordersJson == null || ordersJson.trim().isEmpty) {
      // Seed default orders
      _allOrders = [
        {
          "id": "#ORD-8812",
          "date": "Jul 09, 2026",
          "status": "In Transit",
          "statusStep": 2,
          "total": 1098.98,
          "items": [
            {
              "title": "iPhone 13 Pro",
              "price": 999.00,
              "qty": 1,
              "image": "https://images.unsplash.com/photo-1610438235354-a6fa5549e580?w=150"
            },
            {
              "title": "Wireless Earbuds",
              "price": 49.99,
              "qty": 2,
              "image": "https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=150"
            }
          ]
        },
        {
          "id": "#ORD-7521",
          "date": "Jul 07, 2026",
          "status": "Processing",
          "statusStep": 1,
          "total": 89.99,
          "items": [
            {
              "title": "Leather Wallet",
              "price": 89.99,
              "qty": 1,
              "image": "https://images.unsplash.com/photo-1627124765135-56c6024921f3?w=150"
            }
          ]
        },
        {
          "id": "#ORD-4310",
          "date": "Jun 28, 2026",
          "status": "Delivered",
          "statusStep": 3,
          "total": 1299.00,
          "items": [
            {
              "title": "MacBook Air M2",
              "price": 1299.00,
              "qty": 1,
              "image": "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=150"
            }
          ]
        },
        {
          "id": "#ORD-1029",
          "date": "May 20, 2026",
          "status": "Cancelled",
          "statusStep": -1,
          "total": 25.00,
          "items": [
            {
              "title": "Phone Case",
              "price": 25.00,
              "qty": 1,
              "image": "https://images.unsplash.com/photo-1601597111158-2fceff270190?w=150"
            }
          ]
        }
      ];
      await storage.saveValue('saved_orders', json.encode(_allOrders));
    } else {
      try {
        final List<dynamic> decoded = json.decode(ordersJson);
        _allOrders = decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      } catch (_) {
        _allOrders = [];
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _activeOrders {
    return _allOrders.where((order) {
      final status = order["status"] as String? ?? "";
      return status == "In Transit" || status == "Processing" || status == "Placed" || status == "Active";
    }).toList();
  }

  List<Map<String, dynamic>> get _completedOrders {
    return _allOrders.where((order) {
      final status = order["status"] as String? ?? "";
      return status == "Delivered" || status == "Completed";
    }).toList();
  }

  List<Map<String, dynamic>> get _cancelledOrders {
    return _allOrders.where((order) {
      final status = order["status"] as String? ?? "";
      return status == "Cancelled";
    }).toList();
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            final items = (order["items"] as List).map((e) => Map<String, dynamic>.from(e)).toList();
            final steps = ["Placed", "Processed", "In Transit", "Delivered"];
            final currentStep = order["statusStep"] as int? ?? 1;
            final isCancelled = order["status"] == "Cancelled";

            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  const HeightSpace(24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order ${order["id"]}",
                        style: GoogleFonts.urbanist(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.blackColor,
                        ),
                      ),
                      _buildStatusChip(order["status"] ?? ""),
                    ],
                  ),
                  Text(
                    "Placed on ${order["date"]}",
                    style: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.greyColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const HeightSpace(24),
                  const Divider(),
                  const HeightSpace(16),
                  
                  // Order Timeline Tracker
                  Text(
                    "Order Tracker",
                    style: AppStyles.black15BoldStyle,
                  ),
                  const HeightSpace(16),
                  if (isCancelled)
                    Row(
                      children: [
                        Icon(Icons.cancel, color: Colors.redAccent, size: 24.sp),
                        const WidthSpace(12),
                        Text(
                          "This order has been cancelled.",
                          style: GoogleFonts.urbanist(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: List.generate(steps.length, (index) {
                        final isCompleted = index <= currentStep;
                        final isLast = index == steps.length - 1;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 24.w,
                                  height: 24.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isCompleted
                                        ? AppColors.primaryColor
                                        : Colors.grey[200],
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 14.sp,
                                  ),
                                ),
                                if (!isLast)
                                  Container(
                                    width: 2.w,
                                    height: 30.h,
                                    color: isCompleted
                                        ? AppColors.primaryColor
                                        : Colors.grey[200],
                                  ),
                              ],
                            ),
                            const WidthSpace(16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  steps[index],
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: isCompleted
                                        ? AppColors.blackColor
                                        : AppColors.greyColor,
                                  ),
                                ),
                                Text(
                                  isCompleted
                                      ? "Completed"
                                      : "Pending",
                                  style: GoogleFonts.urbanist(
                                    fontSize: 12.sp,
                                    color: isCompleted
                                        ? AppColors.primaryColor
                                        : AppColors.greyColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }),
                    ),
                  const HeightSpace(24),
                  const Divider(),
                  const HeightSpace(16),

                  // Product Items List
                  Text(
                    "Items",
                    style: AppStyles.black15BoldStyle,
                  ),
                  const HeightSpace(16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const HeightSpace(16),
                    itemBuilder: (context, idx) {
                      final item = items[idx];
                      return Row(
                        children: [
                          Container(
                            width: 60.w,
                            height: 60.w,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8.r),
                              image: DecorationImage(
                                image: NetworkImage(item["image"] ?? ""),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const WidthSpace(16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item["title"] ?? "",
                                  style: GoogleFonts.urbanist(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: AppColors.blackColor,
                                  ),
                                ),
                                const HeightSpace(4),
                                Text(
                                  "Qty: ${item["qty"]}",
                                  style: GoogleFonts.urbanist(
                                    color: AppColors.greyColor,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "\$${(item["price"] as num?)?.toStringAsFixed(2) ?? '0.00'}",
                            style: GoogleFonts.urbanist(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                              color: AppColors.blackColor,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const HeightSpace(24),
                  const Divider(),
                  const HeightSpace(16),

                  // Payment Summary
                  Text(
                    "Payment Summary",
                    style: AppStyles.black15BoldStyle,
                  ),
                  const HeightSpace(16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Subtotal", style: GoogleFonts.urbanist(color: AppColors.secondaryColor)),
                      Text("\$${((order["total"] as num? ?? 10) - 10).toStringAsFixed(2)}",
                          style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, color: AppColors.blackColor)),
                    ],
                  ),
                  const HeightSpace(8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Shipping Fee", style: GoogleFonts.urbanist(color: AppColors.secondaryColor)),
                      Text("\$10.00",
                          style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, color: AppColors.blackColor)),
                    ],
                  ),
                  const HeightSpace(12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Total Amount", style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: AppColors.blackColor)),
                      Text("\$${(order["total"] as num?)?.toStringAsFixed(2) ?? '0.00'}",
                          style: GoogleFonts.urbanist(
                              fontWeight: FontWeight.bold, color: AppColors.primaryColor, fontSize: 16.sp)),
                    ],
                  ),
                  const HeightSpace(24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color fg;
    if (status == "Delivered" || status == "Completed") {
      bg = Colors.green.withOpacity(0.08);
      fg = Colors.green;
    } else if (status == "Cancelled") {
      bg = Colors.red.withOpacity(0.08);
      fg = Colors.red;
    } else {
      bg = AppColors.primaryColor.withOpacity(0.08);
      fg = AppColors.primaryColor;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Text(
        status,
        style: GoogleFonts.urbanist(
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 64.sp, color: AppColors.greyColor),
            const HeightSpace(16),
            Text(
              "No orders found",
              style: GoogleFonts.urbanist(
                fontSize: 16.sp,
                color: AppColors.greyColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const HeightSpace(16),
      itemBuilder: (context, index) {
        final order = orders[index];
        final items = order["items"] as List? ?? [];
        return InkWell(
          onTap: () => _showOrderDetails(order),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey[200]!, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order["id"] ?? "",
                      style: GoogleFonts.urbanist(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blackColor,
                      ),
                    ),
                    _buildStatusChip(order["status"] ?? ""),
                  ],
                ),
                const HeightSpace(4),
                Text(
                  order["date"] ?? "",
                  style: GoogleFonts.urbanist(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const HeightSpace(12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        items.isEmpty
                            ? "No items"
                            : items.length == 1
                                ? "${items[0]['title']}"
                                : "${items[0]['title']} & ${items.length - 1} other item(s)",
                        style: GoogleFonts.urbanist(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackColor,
                        ),
                      ),
                    ),
                    Text(
                      "\$${(order["total"] as num?)?.toStringAsFixed(2) ?? '0.00'}",
                      style: GoogleFonts.urbanist(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Orders',
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.blackColor),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryColor,
          unselectedLabelColor: AppColors.secondaryColor,
          indicatorColor: AppColors.primaryColor,
          labelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 14.sp),
          unselectedLabelStyle: GoogleFonts.urbanist(fontWeight: FontWeight.w500, fontSize: 14.sp),
          tabs: const [
            Tab(text: "Active"),
            Tab(text: "Completed"),
            Tab(text: "Cancelled"),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersList(_activeOrders),
                _buildOrdersList(_completedOrders),
                _buildOrdersList(_cancelledOrders),
              ],
            ),
    );
  }
}
