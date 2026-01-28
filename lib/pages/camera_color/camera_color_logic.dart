import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import '../home/home_logic.dart';
import '../home/home_model.dart';
import '../inspiration/inspiration_logic.dart';
import '../inspiration/inspiration_model.dart';
import '../../services/database_service.dart';

class CameraColorLogic extends GetxController {
  CameraController? cameraController;
  final RxBool isInitialized = false.obs;
  final RxBool isRealTimePicking = true.obs;
  final RxList<int> colorValues = <int>[0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E].obs;
  final RxList<bool> colorLocked = <bool>[false, false, false, false, false].obs;
  final Rx<String?> capturedImagePath = Rx<String?>(null);
  Timer? colorUpdateTimer;

  final RxList<Offset> circlePositions = <Offset>[
    const Offset(0.5, 0.2),
    const Offset(0.5, 0.35),
    const Offset(0.5, 0.5),
    const Offset(0.5, 0.65),
    const Offset(0.5, 0.8),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      
      if (cameras.isEmpty) {
        Get.snackbar(
          'Error',
          'No cameras available',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
        return;
      }

      CameraController? tempController;
      try {
        tempController = CameraController(
          cameras[0],
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.jpeg,
        );
        
        await tempController.initialize().timeout(
          Duration(seconds: 10),
          onTimeout: () {
            throw TimeoutException('Camera initialization timeout');
          },
        );
        
        if (!tempController.value.isInitialized) {
          await tempController.dispose();
          throw Exception('Camera failed to initialize');
        }
        
        cameraController = tempController;
        tempController = null;
        
        await Future.delayed(Duration(milliseconds: 300));
        
        isInitialized.value = true;
      } catch (e) {
        if (tempController != null) {
          try {
            await tempController.dispose();
          } catch (_) {}
        }
        
        if (e.toString().contains('permission') || e.toString().contains('Permission')) {
          await _checkAndRequestPermission();
        } else {
          rethrow;
        }
      }
    } catch (e, stackTrace) {
      isInitialized.value = false;
      Get.snackbar(
        'Error',
        'Camera initialization failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: Duration(seconds: 5),
      );
    }
  }

  Future<void> _checkAndRequestPermission() async {
    var cameraStatus = await Permission.camera.status;
    
    if (cameraStatus.isGranted) {
      await Future.delayed(Duration(milliseconds: 500));
      _initializeCamera();
      return;
    }
    
    if (cameraStatus.isPermanentlyDenied) {
      Get.dialog(
        AlertDialog(
          title: Text('Permission Required'),
          content: Text('Please enable camera permission in settings'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                openAppSettings();
              },
              child: Text('Settings'),
            ),
          ],
        ),
      );
      return;
    }
    
    if (cameraStatus.isDenied) {
      cameraStatus = await Permission.camera.request();
      
      if (cameraStatus.isGranted) {
        await Future.delayed(Duration(milliseconds: 500));
        _initializeCamera();
      } else {
        if (cameraStatus.isPermanentlyDenied) {
          Get.dialog(
            AlertDialog(
              title: Text('Permission Required'),
              content: Text('Please enable camera permission in settings'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Get.back();
                    openAppSettings();
                  },
                  child: Text('Settings'),
                ),
              ],
            ),
          );
        } else {
          Get.snackbar(
            'Permission Required',
            'Camera permission is required to use this feature',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
          );
        }
      }
    }
  }

  void _startColorPicking() {
    colorUpdateTimer?.cancel();
    if (capturedImagePath.value != null) {
      _updateColorsFromImage();
      return;
    }
    // 移除自动拍照逻辑，只在用户点击拍照按钮时才拍照
  }


  Future<void> _updateColorsFromImage() async {
    if (capturedImagePath.value == null) return;
    
    try {
      final file = File(capturedImagePath.value!);
      if (!await file.exists()) return;
      
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return;
      
      final imageWidth = image.width;
      final imageHeight = image.height;
      
      for (int i = 0; i < colorValues.length; i++) {
        if (!colorLocked[i] && i < circlePositions.length) {
          final position = circlePositions[i];
          final x = (position.dx * imageWidth).toInt().clamp(0, imageWidth - 1);
          final y = (position.dy * imageHeight).toInt().clamp(0, imageHeight - 1);
          
          final pixel = image.getPixel(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          final a = pixel.a.toInt();
          
          colorValues[i] = (a << 24) | (r << 16) | (g << 8) | b;
        }
      }
    } catch (e) {
      print('Update colors from image error: $e');
    }
  }


  void toggleRealTimePicking() {
    isRealTimePicking.value = !isRealTimePicking.value;
    if (isRealTimePicking.value) {
      _startColorPicking();
    } else {
      colorUpdateTimer?.cancel();
    }
  }

  void toggleColorLock(int index) {
    colorLocked[index] = !colorLocked[index];
  }

  void updateCirclePosition(int index, Offset newPosition) {
    if (index >= 0 && index < circlePositions.length) {
      circlePositions[index] = newPosition;
      if (!colorLocked[index]) {
        // 只在已拍照的情况下更新颜色，相机预览时不自动拍照
        if (capturedImagePath.value != null) {
          _updateColorsFromImage();
        }
      }
    }
  }


  void closePage() {
    Get.back();
  }

  void exportImage() {
  }

  void openSettings() {
  }

  Future<void> takePicture() async {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      Get.snackbar(
        'Error',
        'Camera is not ready',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    try {
      final XFile image = await cameraController!.takePicture();
      
      capturedImagePath.value = image.path;
      isRealTimePicking.value = false;
      colorUpdateTimer?.cancel();
      
      await _updateColorsFromImage();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to take picture: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  void retakePicture() {
    capturedImagePath.value = null;
    isRealTimePicking.value = true;
    // 移除自动拍照，只显示相机预览
  }

  void saveColorCard() {
  }

  void showPublishSheet() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final isExclusive = false.obs;

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(
          maxHeight: Get.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: MediaQuery.removePadding(
          context: Get.context!,
          removeBottom: true,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text(
                  'Publish Color Palette',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                ),
                SizedBox(height: 20.h),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 20.h),
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Set as Exclusive',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey[800],
                      ),
                    ),
                    Switch(
                      value: isExclusive.value,
                      onChanged: (value) => isExclusive.value = value,
                      activeColor: Colors.blue.shade600,
                    ),
                  ],
                )),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleController.text.trim().isEmpty) {
                        Get.snackbar(
                          'Tip',
                          'Please enter title',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.orange.withOpacity(0.8),
                          colorText: Colors.white,
                        );
                        return;
                      }
                      
                      await publishPalette(
                        titleController.text.trim(),
                        descriptionController.text.trim(),
                        isExclusive.value,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Confirm Publish',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> publishPalette(String title, String description, bool isExclusive) async {
    if (colorValues.length < 5) {
      Get.snackbar(
        'Error',
        'Please extract colors first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    try {
      if (!Get.isRegistered<InspirationLogic>()) {
        Get.put(InspirationLogic());
      }
      final inspirationLogic = Get.find<InspirationLogic>();
      
      final topBarColor = colorValues[0];
      final backgroundColor = colorValues.length > 1 ? colorValues[1] : topBarColor;
      final accentColor = colorValues.length > 2 ? colorValues[2] : topBarColor;
      final lineColors = colorValues.length >= 4 
          ? colorValues.sublist(3, 5)
          : [topBarColor, topBarColor];

      final newPalette = InspirationPalette(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description.isEmpty ? 'Color palette inspiration from camera' : description,
        topBarColor: topBarColor,
        backgroundColor: backgroundColor,
        accentColor: accentColor,
        lineColors: lineColors,
      );

      await inspirationLogic.addUserPublishedPalette(newPalette);

      if (isExclusive) {
        try {
          final dbService = Get.find<DatabaseService>();
          await dbService.insertExclusivePalette(
            id: newPalette.id,
            name: title,
            gradientColors: [
              topBarColor,
              backgroundColor,
              accentColor,
            ],
            swatches: colorValues,
          );
          
          if (!Get.isRegistered<HomeLogic>()) {
            Get.put(HomeLogic());
          }
          final homeLogic = Get.find<HomeLogic>();
          await homeLogic.loadPalettes();
        } catch (e) {
        }
      }

      Get.back();
      await Future.delayed(Duration(milliseconds: 200));
      await inspirationLogic.loadUserPublishedPalettes();
      Get.offAllNamed('/inspiration');
    } catch (e) {
      Get.snackbar(
        'Error',
        'Publish failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    colorUpdateTimer?.cancel();
    _disposeCamera();
    super.onClose();
  }

  Future<void> _disposeCamera() async {
    try {
      if (cameraController != null) {
        await cameraController!.dispose();
        cameraController = null;
      }
    } catch (e) {
    }
  }
}

