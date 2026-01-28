import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../pages/album/album_model.dart';

class AlbumPaletteCard extends StatelessWidget {
  final AlbumPalette palette;

  const AlbumPaletteCard({
    super.key,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.toNamed('/album_detail', arguments: palette);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: _buildTopSection(context),
              ),
              _buildColorSwatches(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopSection(BuildContext context) {
    if (palette.imagePath != null) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
        ),
        child: AspectRatio(
          aspectRatio: 1.0,
          child: FutureBuilder<bool>(
            future: File(palette.imagePath!).exists(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data == true) {
                return Image.file(
                  File(palette.imagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholder();
                  },
                );
              } else {
                return _buildPlaceholder();
              }
            },
          ),
        ),
      );
    }

    if (palette.count != null && palette.isLocked) {
      return AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          padding: EdgeInsets.all(8.w),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFB6C1),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.format_quote,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFF008080),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.format_quote,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (palette.gradientColors != null && palette.gradientColors!.isNotEmpty) {
      return AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette.gradientColors!.map((color) => Color(color)).toList(),
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey[300]!,
              Colors.grey[200]!,
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.image_outlined,
            size: 48.sp,
            color: Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey[300]!,
            Colors.grey[200]!,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 48.sp,
          color: Colors.grey[400],
        ),
      ),
    );
  }

  Widget _buildColorSwatches(BuildContext context) {
    if (palette.swatches.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: palette.swatches.asMap().entries.map((entry) {
          final index = entry.key;
          final swatch = entry.value;
          final isLast = index == palette.swatches.length - 1;
          
          return Expanded(
            child: Container(
              height: 64.w,
              margin: EdgeInsets.only(right: isLast ? 0 : 6.w),
              decoration: BoxDecoration(
                color: Color(swatch.color),
                borderRadius: BorderRadius.circular(4.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

}

