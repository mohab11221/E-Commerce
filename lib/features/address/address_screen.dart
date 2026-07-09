import 'dart:convert';
import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/styling/app_styles.dart';
import 'package:ecommerce_app/core/utils/service_locator.dart';
import 'package:ecommerce_app/core/utils/storage_helper.dart';
import 'package:ecommerce_app/core/widgets/custom_text_field.dart';
import 'package:ecommerce_app/features/address/widgets/address_screen_widgets.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  List<Map<String, dynamic>> _addresses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final storage = sl<StorageHelper>();
    final addressJson = await storage.getValue('saved_addresses');
    
    if (addressJson == null || addressJson.trim().isEmpty) {
      // Seed default addresses
      _addresses = [
        {
          "title": "Home",
          "details": "925 S Chugach St #APT 10, Alaska, USA"
        },
        {
          "title": "Work",
          "details": "1600 Amphitheatre Pkwy, Mountain View, CA, USA"
        }
      ];
      await storage.saveValue('saved_addresses', json.encode(_addresses));
    } else {
      try {
        final List<dynamic> decoded = json.decode(addressJson);
        _addresses = decoded.map((item) => Map<String, dynamic>.from(item)).toList();
      } catch (_) {
        _addresses = [];
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveAddressesToStorage() async {
    final storage = sl<StorageHelper>();
    await storage.saveValue('saved_addresses', json.encode(_addresses));
  }

  void _addAddress(String title, String details) {
    setState(() {
      _addresses.add({
        "title": title,
        "details": details,
      });
    });
    _saveAddressesToStorage();
  }

  void _deleteAddress(int index) {
    setState(() {
      _addresses.removeAt(index);
    });
    _saveAddressesToStorage();
  }

  void _showAddAddressDialog() {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final detailsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            "Add New Address",
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18.sp),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    controller: titleController,
                    hintText: "Address Title (e.g. Home, Office)",
                    width: double.infinity,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return "Title cannot be empty";
                      }
                      return null;
                    },
                  ),
                  const HeightSpace(12),
                  CustomTextField(
                    controller: detailsController,
                    hintText: "Full Address details",
                    width: double.infinity,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return "Address details cannot be empty";
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Cancel",
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  _addAddress(titleController.text.trim(), detailsController.text.trim());
                  Navigator.of(context).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                "Save",
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Address Book',
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18.sp),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.blackColor),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(),
              const HeightSpace(20),
              Text("Saved Address", style: AppStyles.black18BoldStyle),
              const HeightSpace(16),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _addresses.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.place_outlined, size: 64.sp, color: AppColors.greyColor),
                                const HeightSpace(16),
                                Text(
                                  "No addresses saved yet.",
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16.sp,
                                    color: AppColors.greyColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _addresses.length,
                            itemBuilder: (context, index) {
                              final item = _addresses[index];
                              return AddressItemWidget(
                                address: item["title"] ?? "",
                                addressDetails: item["details"] ?? "",
                                onDelete: () => _deleteAddress(index),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAddressDialog,
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
