import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'album_detail_logic.dart';

class AlbumDetailView extends StatelessWidget {
  const AlbumDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<AlbumDetailLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
      backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(context, logic),
        body: Obx(() => _buildImageSection(context, logic)),
        ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AlbumDetailLogic logic) {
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
              Colors.blue.shade50,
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
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.colorize,
              color: Colors.blue.shade600,
              size: 22.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'Image Color Picking',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[900],
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => logic.showPublishSheet(),
          child: Text(
            'Publish',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.blue.shade600,
              fontWeight: FontWeight.w600,
          ),
          ),
        ),
        ],
    );
  }


  Widget _buildImageSection(BuildContext context, AlbumDetailLogic logic) {
    if (logic.currentPalette.value?.imagePath == null) {
      return Center(
        child: Text(
          'No Image',
          style: TextStyle(
            fontSize: 16.sp,
            color: Colors.grey[600],
              ),
            ),
          );
  }

    return Obx(() {
      if (logic.image.value == null) {
        return Center(
          child: CircularProgressIndicator(
            color: Colors.blue.shade600,
          ),
        );
      }

      return SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.all(16.w),
              child: _buildImageWithCircles(context, logic),
            ),
            SizedBox(height: 16.h),
            _buildColorSwatches(context, logic),
            SizedBox(height: 16.h),
          ],
        ),
      );
    });
  }

  Widget _buildImageWithCircles(BuildContext context, AlbumDetailLogic logic) {
    final imagePath = logic.currentPalette.value!.imagePath!;
    final imageWidget = logic.image.value;
    
    if (imageWidget == null) {
      return Container();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final imageAspectRatio = logic.imageWidth.value / logic.imageHeight.value;
        
        double displayWidth;
        double displayHeight;
        double offsetX = 0;
        double offsetY = 0;
        
        displayWidth = availableWidth;
        displayHeight = availableWidth / imageAspectRatio;
        
        return Container(
          width: availableWidth,
          height: displayHeight,
          decoration: BoxDecoration(
            color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
            ),
          ],
        ),
          child: Stack(
            children: [
              Positioned(
                left: offsetX,
                top: offsetY,
                  child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                File(imagePath),
                    width: displayWidth,
                    height: displayHeight,
                fit: BoxFit.contain,
                  ),
                ),
              ),
              ...List.generate(5, (index) {
                return _buildDraggableCircle(
                  context,
                  logic,
                  index,
                  displayWidth,
                  displayHeight,
                  offsetX,
                  offsetY,
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDraggableCircle(
    BuildContext context,
    AlbumDetailLogic logic,
    int index,
    double displayWidth,
    double displayHeight,
    double offsetX,
    double offsetY,
  ) {
    return Obx(() {
      if (logic.circlePositions.isEmpty || logic.imageWidth.value == 0 || logic.imageHeight.value == 0) {
        return const SizedBox.shrink();
      }
      
      final position = logic.circlePositions[index];
      
      final scaleX = displayWidth / logic.imageWidth.value;
      final scaleY = displayHeight / logic.imageHeight.value;
      
      final displayX = position.dx * scaleX + offsetX;
      final displayY = position.dy * scaleY + offsetY;
      
      final circleColor = Color(logic.circleColors[index]);
      final circleSize = 32.w;
      final centerDotSize = 10.w;
      
      return Positioned(
        left: displayX - circleSize / 2,
        top: displayY - circleSize / 2,
        child: GestureDetector(
          onPanUpdate: (details) {
            final RenderBox? box = context.findRenderObject() as RenderBox?;
            if (box == null) return;
            
            final localPosition = box.globalToLocal(details.globalPosition);
            
            final relativeX = (localPosition.dx - offsetX).clamp(0.0, displayWidth);
            final relativeY = (localPosition.dy - offsetY).clamp(0.0, displayHeight);
            
            final originalX = relativeX / scaleX;
            final originalY = relativeY / scaleY;
            
            logic.updateCirclePosition(index, Offset(originalX, originalY));
          },
          child: Container(
            width: circleSize,
            height: circleSize,
                      decoration: BoxDecoration(
              color: circleColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
            child: Center(
              child: Container(
                width: centerDotSize,
                height: centerDotSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                ),
              ),
          ),
        ),
      );
    });
  }

  Widget _buildColorSwatches(BuildContext context, AlbumDetailLogic logic) {
    return Obx(() => Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
              offset: const Offset(0, 2),
          ),
        ],
      ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
              'Extracted Colors',
                    style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[900],
                    ),
                  ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Expanded(
                    child: Container(
                    margin: EdgeInsets.only(right: index < 4 ? 8.w : 0),
                    height: 50.h,
                      decoration: BoxDecoration(
                      color: Color(logic.circleColors[index]),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                  ),
                );
              }),
              ),
            ],
          ),
        ),
    );
  }

}

