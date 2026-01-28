import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../pages/inspiration/inspiration_model.dart';
import '../pages/color_detail/color_detail_model.dart';

class InspirationPaletteCard extends StatelessWidget {
  final InspirationPalette palette;

  const InspirationPaletteCard({
    super.key,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final List<int> allColors = [
          palette.topBarColor,
          palette.accentColor,
          palette.backgroundColor,
          ...palette.lineColors,
        ];
        
        final uniqueColors = allColors.toSet().toList();
        final colorsToShow = uniqueColors.length >= 5 
            ? uniqueColors.take(5).toList()
            : uniqueColors + List.filled(5 - uniqueColors.length, uniqueColors.isNotEmpty ? uniqueColors.last : palette.topBarColor);
        
        final colorDetail = ColorDetail(
          id: palette.id,
          name: palette.title,
          colors: colorsToShow.asMap().entries.map((entry) {
            final index = entry.key;
            final color = entry.value;
            return ColorItem(
              id: '${palette.id}-$index',
              name: 'Color ${index + 1}',
              gradientColors: [palette.topBarColor, palette.backgroundColor],
              mainColor: color,
            );
          }).toList(),
          source: ColorDetailSource.inspiration,
          sourceId: palette.id,
        );
        Get.toNamed('/color_detail', arguments: colorDetail);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              height: 8.h,
              width: double.infinity,
              color: Color(palette.topBarColor),
            ),
            Expanded(
              child: Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(14.w),
                    color: Color(palette.backgroundColor),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(
                              Icons.format_quote,
                              color: Color(palette.accentColor),
                              size: 22.sp,
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              width: 2.5.w,
                              height: 32.h,
                              decoration: BoxDecoration(
                                color: Color(palette.accentColor),
                                borderRadius: BorderRadius.circular(1.5.r),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: palette.lineColors.map((color) {
                              return Container(
                                margin: EdgeInsets.only(bottom: 5.h),
                                height: 2.5.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Color(color),
                                  borderRadius: BorderRadius.circular(2.r),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                            Colors.black.withOpacity(0.85),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            palette.title,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            palette.description,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.white.withOpacity(0.95),
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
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

