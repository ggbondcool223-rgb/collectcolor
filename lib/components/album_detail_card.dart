import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../pages/album/album_model.dart';
import '../pages/color_detail/color_detail_model.dart';

class AlbumDetailCard extends StatelessWidget {
  final AlbumPalette palette;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const AlbumDetailCard({
    super.key,
    required this.palette,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final centerColor = palette.swatches.isNotEmpty
        ? palette.swatches[0].color
        : 0xFF9E9E9E;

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
              gradientColors: palette.gradientColors ?? [swatch.color],
              mainColor: swatch.color,
            );
          }).toList(),
          source: ColorDetailSource.album,
          sourceId: palette.id,
        );
        Get.toNamed('/color_detail', arguments: colorDetail);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Container(
              height: 150.h,
              decoration: BoxDecoration(
                gradient: palette.gradientColors != null && palette.gradientColors!.isNotEmpty
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: palette.gradientColors!.map((color) => Color(color)).toList(),
                      )
                    : null,
                color: palette.gradientColors == null || palette.gradientColors!.isEmpty
                    ? Colors.grey[200]
                    : null,
              ),
              child: Center(
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Color(centerColor),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: palette.swatches.map((swatch) {
                      return Expanded(
                        child: Container(
                          height: 24.w,
                          margin: EdgeInsets.only(right: 4.w),
                          decoration: BoxDecoration(
                            color: Color(swatch.color),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 0.5,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          palette.name,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Row(
                        children: [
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
                    ],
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

