import 'package:ecommerce_app/core/styling/app_colors.dart';
import 'package:ecommerce_app/core/utils/service_locator.dart';
import 'package:ecommerce_app/core/utils/storage_helper.dart';
import 'package:ecommerce_app/core/widgets/custom_text_field.dart';
import 'package:ecommerce_app/core/widgets/primay_button_widget.dart';
import 'package:ecommerce_app/core/widgets/spacing_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class MyDetailsScreen extends StatefulWidget {
  const MyDetailsScreen({super.key});

  @override
  State<MyDetailsScreen> createState() => _MyDetailsScreenState();
}

class _MyDetailsScreenState extends State<MyDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  String _gender = "Male";
  String _dob = "Select Date";
  String _avatarUrl =
      "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150";
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final storage = sl<StorageHelper>();
    final name = await storage.getValue('profile_name') ?? 'mohamed ahmed';
    final email =
        await storage.getValue('profile_email') ?? 'mohamed12@gmail.com';
    final phone = await storage.getValue('profile_phone') ?? '+1 234 567 890';
    final gender = await storage.getValue('profile_gender') ?? 'Male';
    final dob = await storage.getValue('profile_dob') ?? '1995-05-15';
    final avatar =
        await storage.getValue('profile_avatar') ??
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';

    setState(() {
      _nameController.text = name;
      _emailController.text = email;
      _phoneController.text = phone;
      _gender = gender;
      _dob = dob;
      _avatarUrl = avatar;
      _isLoading = false;
    });
  }

  Future<void> _saveProfileData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final storage = sl<StorageHelper>();
    await storage.saveValue('profile_name', _nameController.text);
    await storage.saveValue('profile_email', _emailController.text);
    await storage.saveValue('profile_phone', _phoneController.text);
    await storage.saveValue('profile_gender', _gender);
    await storage.saveValue('profile_dob', _dob);
    await storage.saveValue('profile_avatar', _avatarUrl);

    setState(() {
      _isSaving = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Profile details updated successfully!",
            style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.primaryColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate() async {
    DateTime initialDate = DateTime.tryParse(_dob) ?? DateTime(1995, 5, 15);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.blackColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dob =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Details',
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.blackColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const HeightSpace(20),
                        // Profile Avatar
                        Center(
                          child: InkWell(
                            onTap: _showAvatarPicker,
                            borderRadius: BorderRadius.circular(50.r),
                            child: Stack(
                              children: [
                                Container(
                                  width: 100.w,
                                  height: 100.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primaryColor,
                                      width: 2.w,
                                    ),
                                    image: DecorationImage(
                                      image: NetworkImage(_avatarUrl),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(6.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 16.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const HeightSpace(24),

                        // Full Name
                        Text(
                          "Full Name",
                          style: GoogleFonts.urbanist(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blackColor,
                          ),
                        ),
                        const HeightSpace(8),
                        CustomTextField(
                          controller: _nameController,
                          hintText: "Enter full name",
                          width: double.infinity,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Name cannot be empty";
                            }
                            return null;
                          },
                        ),
                        const HeightSpace(16),

                        // Email Address
                        Text(
                          "Email Address",
                          style: GoogleFonts.urbanist(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blackColor,
                          ),
                        ),
                        const HeightSpace(8),
                        CustomTextField(
                          controller: _emailController,
                          hintText: "Enter email address",
                          width: double.infinity,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Email cannot be empty";
                            }
                            if (!RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            ).hasMatch(val.trim())) {
                              return "Enter a valid email address";
                            }
                            return null;
                          },
                        ),
                        const HeightSpace(16),

                        // Phone Number
                        Text(
                          "Phone Number",
                          style: GoogleFonts.urbanist(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blackColor,
                          ),
                        ),
                        const HeightSpace(8),
                        CustomTextField(
                          controller: _phoneController,
                          hintText: "Enter phone number",
                          width: double.infinity,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return "Phone number cannot be empty";
                            }
                            return null;
                          },
                        ),
                        const HeightSpace(16),

                        // Gender Select
                        Text(
                          "Gender",
                          style: GoogleFonts.urbanist(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blackColor,
                          ),
                        ),
                        const HeightSpace(8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _gender = "Male"),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  decoration: BoxDecoration(
                                    color: _gender == "Male"
                                        ? AppColors.primaryColor.withOpacity(
                                            0.1,
                                          )
                                        : const Color(0xffF7F8F9),
                                    border: Border.all(
                                      color: _gender == "Male"
                                          ? AppColors.primaryColor
                                          : const Color(0xffE8ECF4),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Male",
                                      style: GoogleFonts.urbanist(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w600,
                                        color: _gender == "Male"
                                            ? AppColors.primaryColor
                                            : AppColors.blackColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const WidthSpace(16),
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _gender = "Female"),
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  decoration: BoxDecoration(
                                    color: _gender == "Female"
                                        ? AppColors.primaryColor.withOpacity(
                                            0.1,
                                          )
                                        : const Color(0xffF7F8F9),
                                    border: Border.all(
                                      color: _gender == "Female"
                                          ? AppColors.primaryColor
                                          : const Color(0xffE8ECF4),
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Female",
                                      style: GoogleFonts.urbanist(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w600,
                                        color: _gender == "Female"
                                            ? AppColors.primaryColor
                                            : AppColors.blackColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const HeightSpace(16),

                        // Date of Birth
                        Text(
                          "Date of Birth",
                          style: GoogleFonts.urbanist(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.blackColor,
                          ),
                        ),
                        const HeightSpace(8),
                        InkWell(
                          onTap: _selectDate,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 18.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffF7F8F9),
                              border: Border.all(
                                color: const Color(0xffE8ECF4),
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _dob,
                                  style: GoogleFonts.urbanist(
                                    fontSize: 15.sp,
                                    color: AppColors.blackColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.greyColor,
                                  size: 20.sp,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const HeightSpace(32),

                        // Save Button
                        Center(
                          child: _isSaving
                              ? const CircularProgressIndicator()
                              : PrimayButtonWidget(
                                  buttonText: "Save Changes",
                                  width: double.infinity,
                                  onPress: _saveProfileData,
                                ),
                        ),
                        const HeightSpace(32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  void _showAvatarPicker() {
    final presets = [
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
      'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
    ];

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Choose Profile Picture",
                style: GoogleFonts.urbanist(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: AppColors.blackColor,
                ),
              ),
              const HeightSpace(16),
              SizedBox(
                height: 120.h,
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: presets.length,
                  itemBuilder: (context, index) {
                    final url = presets[index];
                    final isSelected = _avatarUrl == url;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _avatarUrl = url;
                        });
                        Navigator.pop(context);
                      },
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : Colors.grey[300]!,
                                width: isSelected ? 3.w : 1.w,
                              ),
                              image: DecorationImage(
                                image: NetworkImage(url),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 12.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
