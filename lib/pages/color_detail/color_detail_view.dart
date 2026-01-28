import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'color_detail_logic.dart';

class ColorDetailView extends StatelessWidget {
  const ColorDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<ColorDetailLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
      backgroundColor: Colors.white,
        appBar: _buildAppBar(context, logic),
        body: Obx(() {
              if (logic.colorDetail.value == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildColorCircle(context, logic),
                              SizedBox(height: 50.h),
                              _buildColorSwatches(context, logic),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  _buildBottomNavBar(context, logic),
                ],
              );
            }),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ColorDetailLogic logic) {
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
      leading: IconButton(
        onPressed: () => Get.back(),
        icon: Icon(
          Icons.arrow_back,
          color: Colors.grey[900],
          size: 24.sp,
        ),
      ),
      centerTitle: true,
      title: Obx(() {
        final name = logic.colorDetail.value?.name ?? 'Exclusive Color Card';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star,
              color: Colors.pink.shade600,
              size: 22.sp,
              ),
            SizedBox(width: 8.w),
            Text(
              name,
                  style: TextStyle(
                fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                color: Colors.grey[900],
                letterSpacing: 1,
              ),
            ),
          ],
        );
      }),
      );
  }

  Widget _buildColorCircle(BuildContext context, ColorDetailLogic logic) {
    final colors = logic.colorDetail.value!.colors;

    return Container(
      height: 320.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: PageView.builder(
        controller: logic.pageController,
        onPageChanged: logic.onPageChanged,
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final colorItem = colors[index];
          return Center(
            child: Container(
              width: 280.w,
              height: 280.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.0,
                  colors: colorItem.gradientColors.map((color) => Color(color)).toList(),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(colorItem.mainColor).withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 15,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorSwatches(BuildContext context, ColorDetailLogic logic) {
    final colors = logic.colorDetail.value!.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: colors.asMap().entries.map((entry) {
          final index = entry.key;
          final colorItem = entry.value;
          final isSelected = logic.currentIndex.value == index;

          return GestureDetector(
            onTap: () {
              logic.pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: isSelected ? 60.w : 50.w,
                  height: isSelected ? 60.w : 50.w,
                  decoration: BoxDecoration(
                    color: Color(colorItem.mainColor),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.black : Colors.grey[300]!,
                      width: isSelected ? 3 : 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Color(colorItem.mainColor).withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 3,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  colorItem.name,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.black : Colors.grey[700],
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, ColorDetailLogic logic) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Obx(() => _buildBottomNavItem(
              context,
              icon: logic.isFavorite.value ? Icons.favorite : Icons.favorite_border,
              iconColor: logic.isFavorite.value ? Colors.red : Colors.grey[700],
              label: 'Favorite',
              onTap: logic.toggleFavorite,
            )),
            _buildBottomNavItem(
              context,
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: logic.editColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    String? label,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24.sp,
              color: iconColor ?? Colors.grey[700],
            ),
            if (label != null) ...[
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: iconColor ?? Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

