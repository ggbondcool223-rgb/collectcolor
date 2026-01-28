import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../pages/home/home_model.dart';
import '../pages/color_detail/color_detail_model.dart';

class PaletteCard extends StatelessWidget {
  final ColorPalette palette;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const PaletteCard({
    super.key,
    required this.palette,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final colorDetail = ColorDetail(
          id: palette.id,
          name: palette.name,
          colors: palette.swatches.asMap().entries.map((entry) {
            final index = entry.key;
            final swatch = entry.value;
            return ColorItem(
              id: '${palette.id}-$index',
              name: 'Color ${index + 1}',
              gradientColors: palette.gradientColors,
              mainColor: swatch.color,
            );
          }).toList(),
          source: ColorDetailSource.home,
          sourceId: palette.id,
        );
        Get.toNamed('/color_detail', arguments: colorDetail);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Container(
              height: 120.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette.gradientColors.map((color) => Color(color)).toList(),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(16.w),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          palette.name,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (onDelete != null)
                        GestureDetector(
                          onTap: onDelete,
                          child: Padding(
                            padding: EdgeInsets.all(8.w),
                            child: Icon(
                              Icons.delete_outline,
                              size: 20.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      if (onEdit != null)
                        GestureDetector(
                          onTap: onEdit,
                          child: Padding(
                            padding: EdgeInsets.all(8.w),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 20.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: palette.swatches.map((swatch) {
                      return Container(
                        width: 40.w,
                        height: 40.w,
                        margin: EdgeInsets.only(right: 8.w),
                        decoration: BoxDecoration(
                          color: Color(swatch.color),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 1,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

