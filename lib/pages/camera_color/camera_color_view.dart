import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'camera_color_logic.dart';

class CameraColorView extends StatelessWidget {
  const CameraColorView({super.key});

  @override
  Widget build(BuildContext context) {
    final logic = Get.find<CameraColorLogic>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(context, logic),
        body: Obx(() => _buildCameraSection(context, logic)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, CameraColorLogic logic) {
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
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.camera_alt,
            color: Colors.blue.shade600,
            size: 22.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'Camera Color Picking',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey[900],
              letterSpacing: 1,
            ),
          ),
        ],
      ),
      actions: [
        Obx(() {
          final hasImage = logic.capturedImagePath.value != null;
          if (!hasImage) return const SizedBox.shrink();
          return TextButton(
            onPressed: () => logic.showPublishSheet(),
            child: Text(
              'Publish',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.blue.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCameraSection(BuildContext context, CameraColorLogic logic) {
    if (!logic.isInitialized.value || 
        logic.cameraController == null || 
        !logic.cameraController!.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.blue.shade600,
            ),
            SizedBox(height: 16.h),
            Text(
              'Initializing camera...',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: _buildCameraWithCircles(context, logic),
        ),
        _buildColorSwatches(context, logic),
      ],
    );
  }

  Widget _buildCameraWithCircles(BuildContext context, CameraColorLogic logic) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;
        
        return Obx(() {
          final imagePath = logic.capturedImagePath.value;
          
          return Stack(
            children: [
              SizedBox.expand(
                child: imagePath != null
                    ? Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                      )
                    : CameraPreview(logic.cameraController!),
              ),
              if (imagePath != null)
                ...List.generate(5, (index) {
                  return _buildDraggableCircle(
                    context,
                    logic,
                    index,
                    availableWidth,
                    availableHeight,
                  );
                }),
            ],
          );
        });
      },
    );
  }

  Widget _buildDraggableCircle(
    BuildContext context,
    CameraColorLogic logic,
    int index,
    double displayWidth,
    double displayHeight,
  ) {
    return Obx(() {
      if (logic.circlePositions.isEmpty) {
        return const SizedBox.shrink();
      }
      
      final position = logic.circlePositions[index];
      final displayX = position.dx * displayWidth;
      final displayY = position.dy * displayHeight;
      
      final circleColor = Color(logic.colorValues[index]);
      final circleSize = 32.w;
      final centerDotSize = 10.w;
      
      return Positioned(
        left: displayX - circleSize / 2,
        top: displayY - circleSize / 2,
        child: GestureDetector(
          onTap: () => logic.toggleColorLock(index),
          onPanUpdate: (details) {
            final RenderBox? box = context.findRenderObject() as RenderBox?;
            if (box == null) return;
            
            final localPosition = box.globalToLocal(details.globalPosition);
            
            final relativeX = localPosition.dx.clamp(0.0, displayWidth);
            final relativeY = localPosition.dy.clamp(0.0, displayHeight);
            
            final originalX = relativeX / displayWidth;
            final originalY = relativeY / displayHeight;
            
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

  Widget _buildColorSwatches(BuildContext context, CameraColorLogic logic) {
    return Obx(() {
      final imagePath = logic.capturedImagePath.value;
      final hasImage = imagePath != null && imagePath.isNotEmpty;
      
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasImage) ...[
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
                        color: Color(logic.colorValues[index]),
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
              SizedBox(height: 16.h),
            ],
            Center(
              child: hasImage
                  ? _buildRetakeButton(context, logic)
                  : _buildCaptureButton(context, logic),
            ),
          ],
        ),
      );
    });
  }


  Widget _buildCaptureButton(BuildContext context, CameraColorLogic logic) {
    return GestureDetector(
      onTap: () => logic.takePicture(),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.blue.shade600,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          'Take Picture',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildRetakeButton(BuildContext context, CameraColorLogic logic) {
    return GestureDetector(
      onTap: () => logic.retakePicture(),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.orange.shade600,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          'Retake',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

