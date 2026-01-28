import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'home_logic.dart';
import '../../components/palette_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<HomeLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
      backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(context),
        body: _buildPaletteList(context, logic),
        bottomNavigationBar: _buildBottomNavBar(context, logic),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.pink.shade50,
            ],
          ),
        ),
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star,
            color: Colors.pink.shade600,
            size: 22.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'Exclusive',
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

  Widget _buildPaletteList(BuildContext context, HomeLogic logic) {
    return Obx(() {
    if (logic.palettes.isEmpty) {
      return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.1),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.star_outline,
                  size: 64.sp,
                  color: Colors.pink.shade300,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
          'No Palettes',
          style: TextStyle(
                  fontSize: 18.sp,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Start creating your exclusive color cards',
                style: TextStyle(
                  fontSize: 14.sp,
            color: Colors.grey[600],
          ),
              ),
            ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: logic.palettes.length,
      itemBuilder: (context, index) {
        final palette = logic.palettes[index];
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 300 + (index * 50)),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: PaletteCard(
          palette: palette,
            ),
        );
      },
    );
    });
  }

  Widget _buildBottomNavBar(BuildContext context, HomeLogic logic) {
    return Obx(() => Container(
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
            color: Colors.pink.withOpacity(0.05),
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
                isActive: logic.currentTabIndex.value == 0,
                onTap: () {
                  if (Get.currentRoute != '/home') {
                    Get.offAllNamed('/home');
                  }
                },
              ),
              _buildNavItem(
                context,
                icon: Icons.lightbulb_outline,
                label: 'Inspiration',
                isActive: logic.currentTabIndex.value == 1,
                onTap: () => Get.toNamed('/inspiration'),
              ),
              _buildNavItem(
                context,
                icon: Icons.photo_library_outlined,
                label: 'Album',
                isActive: logic.currentTabIndex.value == 2,
                onTap: () => Get.toNamed('/album'),
              ),
              _buildNavItem(
                context,
                icon: Icons.settings_outlined,
                label: 'My',
                isActive: logic.currentTabIndex.value == 3,
                onTap: () => Get.toNamed('/profile'),
              ),
            ],
          ),
        ),
      ),
    ));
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
            color: Colors.pink.shade400,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.pink.withOpacity(0.3),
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
          color: isActive ? Colors.pink.shade50 : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
              color: isActive ? Colors.pink.shade600 : Colors.grey[600],
              size: 22.sp,
          ),
          if (label.isNotEmpty) ...[
              SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                  fontSize: 10.sp,
                  color: isActive ? Colors.pink.shade600 : Colors.grey[600],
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

