import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../album/album_model.dart';
import '../home/home_model.dart';
import '../home/home_logic.dart';
import '../inspiration/inspiration_logic.dart';
import '../inspiration/inspiration_model.dart';
import '../../services/database_service.dart';

class AlbumDetailLogic extends GetxController {
  final RxList<AlbumPalette> palettes = <AlbumPalette>[].obs;
  final RxList<int> colorBarColors = <int>[].obs;
  final Rx<AlbumPalette?> currentPalette = Rx<AlbumPalette?>(null);
  final RxList<int> circleColors = <int>[0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E, 0xFF9E9E9E].obs;
  final RxList<Offset> circlePositions = <Offset>[].obs;
  final Rx<ui.Image?> image = Rx<ui.Image?>(null);
  final RxDouble imageWidth = 0.0.obs;
  final RxDouble imageHeight = 0.0.obs;

  @override
  void onReady() {
    super.onReady();
    final arguments = Get.arguments;
    if (arguments != null && arguments is AlbumPalette) {
      currentPalette.value = arguments;
      _initColorBar();
      _loadImage();
    } else {
    _initPalettes();
    _initColorBar();
    }
  }

  void _initPalettes() {
    palettes.value = [
      AlbumPalette(
        id: '1',
        name: '云上之都',
        gradientColors: [
          0xFF80CBC4,
          0xFF4DB6AC,
          0xFF008080,
        ],
        swatches: [
          PaletteColor(color: 0xFF008080),
          PaletteColor(color: 0xFF80CBC4),
          PaletteColor(color: 0xFFB2DFDB),
          PaletteColor(color: 0xFFE0F2F1),
          PaletteColor(color: 0xFFFFF9C4),
        ],
      ),
      AlbumPalette(
        id: '2',
        name: '别样',
        gradientColors: [
          0xFFFFE4B5,
          0xFFFFF8DC,
          0xFFF5F5DC,
        ],
        swatches: [
          PaletteColor(color: 0xFFE6D5B8),
          PaletteColor(color: 0xFFFFF8DC),
          PaletteColor(color: 0xFFD2B48C),
          PaletteColor(color: 0xFFD3D3D3),
          PaletteColor(color: 0xFFE0E0E0),
        ],
      ),
      AlbumPalette(
        id: '3',
        name: '自定义取色202512292024',
        gradientColors: [
          0xFF8B0000,
          0xFFA0522D,
          0xFFCD5C5C,
        ],
        swatches: [
          PaletteColor(color: 0xFF8B0000),
          PaletteColor(color: 0xFFF5DEB3),
          PaletteColor(color: 0xFFFF1493),
          PaletteColor(color: 0xFFFFB6C1),
          PaletteColor(color: 0xFFFFC0CB),
        ],
      ),
    ];
  }

  void _initColorBar() {
    colorBarColors.value = [
      0xFF2F2F2F,
      0xFFE0E0E0,
      0xFF8B7355,
      0xFFD2B48C,
      0xFFF5DEB3,
      0xFFE6D5B8,
      0xFFFFF8DC,
      0xFFFFFACD,
    ];
  }

  Future<void> _loadImage() async {
    if (currentPalette.value?.imagePath == null) return;
    
    try {
      final file = File(currentPalette.value!.imagePath!);
      if (!await file.exists()) return;
      
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      
      image.value = frame.image;
      imageWidth.value = frame.image.width.toDouble();
      imageHeight.value = frame.image.height.toDouble();
      
      _initCirclePositions();
      _updateColors();
    } catch (e) {
    }
  }

  void _initCirclePositions() {
    if (imageWidth.value == 0 || imageHeight.value == 0) return;
    
    circlePositions.value = List.generate(5, (index) {
      final y = imageHeight.value / 6 * (index + 1);
      return Offset(imageWidth.value / 2, y);
    });
  }

  void updateCirclePosition(int index, Offset newPosition) {
    if (index < 0 || index >= circlePositions.length) return;
    
    final clampedX = newPosition.dx.clamp(0.0, imageWidth.value);
    final clampedY = newPosition.dy.clamp(0.0, imageHeight.value);
    
    circlePositions[index] = Offset(clampedX, clampedY);
    _updateColorAt(index);
  }

  Future<void> _updateColorAt(int index) async {
    if (image.value == null || index < 0 || index >= circlePositions.length) return;
    
    try {
      final position = circlePositions[index];
      final x = position.dx.toInt();
      final y = position.dy.toInt();
      
      if (x < 0 || x >= imageWidth.value.toInt() || 
          y < 0 || y >= imageHeight.value.toInt()) return;
      
      final byteData = await image.value!.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      
      if (byteData == null) return;
      
      final pixelIndex = (y * imageWidth.value.toInt() + x) * 4;
      final r = byteData.getUint8(pixelIndex);
      final g = byteData.getUint8(pixelIndex + 1);
      final b = byteData.getUint8(pixelIndex + 2);
      final a = byteData.getUint8(pixelIndex + 3);
      
      final color = (a << 24) | (r << 16) | (g << 8) | b;
      circleColors[index] = color;
    } catch (e) {
    }
  }

  Future<void> _updateColors() async {
    for (int i = 0; i < circlePositions.length; i++) {
      await _updateColorAt(i);
    }
  }

  void deletePalette(String id) {
    palettes.removeWhere((palette) => palette.id == id);
  }

  void editPalette(String id) {
  }

  void closePage() {
    Get.back();
  }

  void exportImage() {
  }

  void addNew() {
  }

  void selectImage() {
  }

  void openSettings() {
  }

  void savePalette() {
  }

  void showPublishSheet() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final isExclusive = false.obs;

    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(Get.context!).size.height * 0.9,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Publish to Inspiration',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[900],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                    ),
                  ],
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
    if (circleColors.length < 5) {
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
      
      final topBarColor = circleColors[0];
      final backgroundColor = circleColors.length > 1 ? circleColors[1] : topBarColor;
      final accentColor = circleColors.length > 2 ? circleColors[2] : topBarColor;
      final lineColors = circleColors.length >= 4 
          ? circleColors.sublist(3, 5)
          : [topBarColor, topBarColor];

      final newPalette = InspirationPalette(
        id: 'user-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description.isEmpty ? 'Color palette inspiration from album' : description,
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
            swatches: circleColors,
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
    super.onClose();
  }
}

