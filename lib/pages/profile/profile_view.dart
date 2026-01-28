import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'profile_logic.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<ProfileLogic>();
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(context),
        body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 16.h),
                    // _buildHeroSection(context, logic),
                    SizedBox(height: 16.h),
                    _buildCombinedSection(context, logic),
                    SizedBox(height: 16.h),
                    _buildVersionInfo(),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
        bottomNavigationBar: _buildBottomNavBar(context, logic),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.grey.shade50,
            ],
          ),
        ),
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.settings,
            color: Colors.grey.shade700,
            size: 22.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'My',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, ProfileLogic logic) {
    return GestureDetector(
      onTap: () => logic.openProfileCenter(),
      child: Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Obx(() => Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      Colors.deepPurple,
                      Colors.blue,
                      Colors.green,
                      Colors.yellow,
                      Colors.orange,
                      Colors.deepPurple,
                    ],
                    stops: const [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
                  ),
                ),
                child: logic.userAvatar.value.isEmpty
                    ? Center(
                        child: Container(
                          width: 70.w,
                          height: 70.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person,
                            size: 40.sp,
                            color: Colors.deepPurple,
                          ),
                        ),
                      )
                    : ClipOval(
                          child: Image.file(
                            File(logic.userAvatar.value),
                          width: 80.w,
                          height: 80.w,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Container(
                                width: 70.w,
                                height: 70.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person,
                                  size: 40.sp,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              )),
          SizedBox(width: 16.w),
          Expanded(
            child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      logic.userName.value,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[900],
                      ),
                    ),
                      if (logic.userBio.value.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                          logic.userBio.value,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                    ),
                      ],
                  ],
                )),
          ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCombinedSection(BuildContext context, ProfileLogic logic) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            context,
            icon: Icons.favorite,
            title: 'My Favorites',
            onTap: () {
              Get.toNamed('/favorites');
            },
          ),
          _buildDivider(),
          _buildMenuItem(
            context,
            icon: Icons.description_outlined,
            title: 'User Manual',
            onTap: logic.openUserManual,
          ),
          _buildDivider(),
          _buildMenuItem(
            context,
            icon: Icons.send_outlined,
            title: 'Feedback',
            onTap: logic.sendFeedback,
          ),
          _buildDivider(),
          // _buildMenuItem(
          //   context,
          //   icon: Icons.visibility_off_outlined,
          //   title: 'Privacy Policy',
          //   onTap: logic.openPrivacyPolicy,
          // ),
          _buildDivider(),
          // _buildMenuItem(
          //   context,
          //   icon: Icons.description_outlined,
          //   title: 'Terms of Service',
          //   onTap: logic.openTermsOfService,
          // ),
        ],
      ),
    );
  }



  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: Colors.grey[700],
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[800],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20.sp,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 48.w,
      color: Colors.grey[200],
    );
  }

  Widget _buildVersionInfo() {
    return Center(
      child: Text(
        'Version: 1.0.0',
        style: TextStyle(
          fontSize: 12.sp,
          color: Colors.grey[500],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, ProfileLogic logic) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
            spreadRadius: 5,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 60.h,
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildNavItem(
                context,
                icon: Icons.star,
                label: 'Exclusive',
                isActive: false,
                onTap: () => Get.offAllNamed('/home'),
              ),
              _buildNavItem(
                context,
                icon: Icons.lightbulb_outline,
                label: 'Inspiration',
                isActive: false,
                onTap: () => Get.toNamed('/inspiration'),
              ),
              _buildNavItem(
                context,
                icon: Icons.photo_library_outlined,
                label: 'Album',
                isActive: false,
                onTap: () => Get.toNamed('/album'),
              ),
              _buildNavItem(
                context,
                icon: Icons.settings_outlined,
                label: 'My',
                isActive: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    bool isCenter = false,
  }) {
    if (isCenter) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56.w,
          height: 56.w,
          decoration: BoxDecoration(
            color: Colors.grey.shade700,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 28.sp,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isActive ? Colors.grey.shade100 : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
              color: isActive ? Colors.grey.shade800 : Colors.grey[600],
              size: 22.sp,
          ),
          if (label.isNotEmpty) ...[
              SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                  fontSize: 10.sp,
                  color: isActive ? Colors.grey.shade800 : Colors.grey[600],
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ],
        ),
      ),
    );
  }
}

