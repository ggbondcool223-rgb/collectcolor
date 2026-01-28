import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;
import 'color_detail_model.dart';
import '../../services/favorite_service.dart';
import '../../services/database_service.dart';
import '../home/home_logic.dart';
import '../home/home_model.dart';
import '../inspiration/inspiration_logic.dart';
import '../inspiration/inspiration_model.dart';

enum ColorFormat {
  hex,
  rgb,
  hsl,
  hsv,
  cmyk,
}

class ColorDetailLogic extends GetxController {
  final Rx<ColorDetail?> colorDetail = Rx<ColorDetail?>(null);
  final RxInt currentIndex = 0.obs;
  final Rx<ColorFormat> colorFormat = ColorFormat.rgb.obs;
  final PageController pageController = PageController();
  final RxBool isFavorite = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments != null && arguments is ColorDetail) {
      colorDetail.value = arguments;
    } else {
      _initDefaultData();
    }
  }
  
  @override
  void onReady() {
    super.onReady();
    _checkFavoriteStatus();
  }
  
  void _checkFavoriteStatus() {
    if (colorDetail.value != null) {
      final favoriteService = Get.find<FavoriteService>();
      favoriteService.isFavorite(colorDetail.value!.id).then((value) {
        isFavorite.value = value;
      });
    }
  }

  void _initDefaultData() {
    colorDetail.value = ColorDetail(
      id: '1',
      name: 'Tomato List',
      colors: [
        ColorItem(
          id: '1',
          name: 'White',
          gradientColors: [0xFFFFFFFF, 0xFFF5F5F5],
          mainColor: 0xFFFFFFFF,
        ),
        ColorItem(
          id: '2',
          name: 'Cinnamon Red',
          gradientColors: [0xFFFF0000, 0xFFFFB6C1],
          mainColor: 0xFFFF0000,
        ),
        ColorItem(
          id: '3',
          name: 'Melon Red',
          gradientColors: [0xFFFF6347, 0xFFFFB6C1],
          mainColor: 0xFFFF6347,
        ),
        ColorItem(
          id: '4',
          name: 'Conch Red',
          gradientColors: [0xFFCD5C5C, 0xFFFFA07A],
          mainColor: 0xFFCD5C5C,
        ),
        ColorItem(
          id: '5',
          name: 'Golden Oriole',
          gradientColors: [0xFFFFD700, 0xFFFFF8DC],
          mainColor: 0xFFFFD700,
        ),
      ],
    );
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  Future<void> toggleFavorite() async {
    if (colorDetail.value == null) return;
    
    final favoriteService = Get.find<FavoriteService>();
    await favoriteService.toggleFavorite(colorDetail.value!);
    final favoriteStatus = await favoriteService.isFavorite(colorDetail.value!.id);
    isFavorite.value = favoriteStatus;
    
    Get.snackbar(
      favoriteStatus ? 'Favorited' : 'Unfavorited',
      favoriteStatus 
        ? 'Color card added to favorites'
        : 'Color card removed from favorites',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.black87,
      colorText: Colors.white,
    );
  }

  void editColor() {
    if (colorDetail.value == null) return;
    
    final currentColorItem = colorDetail.value!.colors[currentIndex.value];
    Get.bottomSheet(
      _EditColorBottomSheet(
        initialColor: Color(currentColorItem.mainColor),
        onColorChanged: (newColor) {
          final updatedColors = List<ColorItem>.from(colorDetail.value!.colors);
          final newColorValue = newColor.value;
          final lighterColor = Color.fromRGBO(
            (newColor.red * 0.7 + 255 * 0.3).round(),
            (newColor.green * 0.7 + 255 * 0.3).round(),
            (newColor.blue * 0.7 + 255 * 0.3).round(),
            1.0,
          );
          updatedColors[currentIndex.value] = ColorItem(
            id: currentColorItem.id,
            name: currentColorItem.name,
            gradientColors: [newColorValue, lighterColor.value],
            mainColor: newColorValue,
          );
          final updatedColorDetail = ColorDetail(
            id: colorDetail.value!.id,
            name: colorDetail.value!.name,
            colors: updatedColors,
            source: colorDetail.value!.source,
            sourceId: colorDetail.value!.sourceId,
          );
          colorDetail.value = updatedColorDetail;
          _updateSourceList(updatedColorDetail);
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
    );
  }

  void viewBook() {
  }

  void _updateSourceList(ColorDetail updatedColorDetail) {
    if (updatedColorDetail.source == null) return;
    
    try {
      switch (updatedColorDetail.source!) {
        case ColorDetailSource.home:
          _updateHomePalette(updatedColorDetail);
          break;
        case ColorDetailSource.inspiration:
          _updateInspirationPalette(updatedColorDetail);
          break;
        case ColorDetailSource.album:
          break;
        case ColorDetailSource.favorites:
          break;
      }
    } catch (e) {
    }
  }

  void _updateHomePalette(ColorDetail colorDetail) {
    try {
      if (!Get.isRegistered<HomeLogic>()) return;
      
      final homeLogic = Get.find<HomeLogic>();
      final paletteIndex = homeLogic.palettes.indexWhere((p) => p.id == colorDetail.id);
      
      if (paletteIndex != -1) {
        final updatedSwatches = colorDetail.colors.map((color) => PaletteColor(color: color.mainColor)).toList();
        final updatedGradientColors = colorDetail.colors.isNotEmpty 
            ? colorDetail.colors[0].gradientColors 
            : homeLogic.palettes[paletteIndex].gradientColors;
        
        homeLogic.palettes[paletteIndex] = ColorPalette(
          id: colorDetail.id,
          name: colorDetail.name,
          gradientColors: updatedGradientColors,
          swatches: updatedSwatches,
        );
        
        final dbService = DatabaseService.to;
        dbService.insertExclusivePalette(
          id: colorDetail.id,
          name: colorDetail.name,
          gradientColors: updatedGradientColors,
          swatches: updatedSwatches.map((swatch) => swatch.color).toList(),
        );
      }
    } catch (e) {
    }
  }

  void _updateInspirationPalette(ColorDetail colorDetail) {
    try {
      if (!Get.isRegistered<InspirationLogic>()) return;
      
      final inspirationLogic = Get.find<InspirationLogic>();
      final paletteIndex = inspirationLogic.userPublishedPalettes.indexWhere((p) => p.id == colorDetail.id);
      
      if (paletteIndex != -1) {
        final colors = colorDetail.colors.map((c) => c.mainColor).toList();
        final topBarColor = colors.isNotEmpty ? colors[0] : 0xFF9E9E9E;
        final backgroundColor = colors.length > 1 ? colors[1] : topBarColor;
        final accentColor = colors.length > 2 ? colors[2] : topBarColor;
        final lineColors = colors.length >= 4 
            ? colors.sublist(3, colors.length >= 5 ? 5 : colors.length)
            : [topBarColor, topBarColor];
        
        final updatedPalette = InspirationPalette(
          id: colorDetail.id,
          title: colorDetail.name,
          description: inspirationLogic.userPublishedPalettes[paletteIndex].description,
          topBarColor: topBarColor,
          backgroundColor: backgroundColor,
          accentColor: accentColor,
          lineColors: lineColors,
        );
        
        inspirationLogic.userPublishedPalettes[paletteIndex] = updatedPalette;
        inspirationLogic.refreshPalettes();
        
        final dbService = DatabaseService.to;
        dbService.insertUserPublishedPalette(
          id: updatedPalette.id,
          title: updatedPalette.title,
          description: updatedPalette.description,
          topBarColor: updatedPalette.topBarColor,
          backgroundColor: updatedPalette.backgroundColor,
          accentColor: updatedPalette.accentColor,
          lineColors: updatedPalette.lineColors,
        );
      }
    } catch (e) {
    }
  }


  void toggleColorFormat() {
    final formats = ColorFormat.values;
    final currentIndex = formats.indexOf(colorFormat.value);
    final nextIndex = (currentIndex + 1) % formats.length;
    colorFormat.value = formats[nextIndex];
  }

  String getColorValueText(int colorValue) {
    final color = Color(colorValue);
    switch (colorFormat.value) {
      case ColorFormat.hex:
        return _toHex(color);
      case ColorFormat.rgb:
        return _toRgb(color);
      case ColorFormat.hsl:
        return _toHsl(color);
      case ColorFormat.hsv:
        return _toHsv(color);
      case ColorFormat.cmyk:
        return _toCmyk(color);
    }
  }

  String _toHex(Color color) {
    return 'HEX\n#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  String _toRgb(Color color) {
    return 'RGB\n(${color.red}, ${color.green}, ${color.blue})';
  }

  String _toHsl(Color color) {
    final r = color.red / 255.0;
    final g = color.green / 255.0;
    final b = color.blue / 255.0;

    final max = math.max(math.max(r, g), b);
    final min = math.min(math.min(r, g), b);
    final delta = max - min;

    double h = 0;
    double s = 0;
    final l = (max + min) / 2;

    if (delta != 0) {
      s = l > 0.5 ? delta / (2 - max - min) : delta / (max + min);

      if (max == r) {
        h = ((g - b) / delta) + (g < b ? 6 : 0);
      } else if (max == g) {
        h = (b - r) / delta + 2;
      } else {
        h = (r - g) / delta + 4;
      }
      h /= 6;
    }

    return 'HSL\n(${(h * 360).round()}, ${(s * 100).round()}%, ${(l * 100).round()}%)';
  }

  String _toHsv(Color color) {
    final r = color.red / 255.0;
    final g = color.green / 255.0;
    final b = color.blue / 255.0;

    final max = math.max(math.max(r, g), b);
    final min = math.min(math.min(r, g), b);
    final delta = max - min;

    double h = 0;
    final s = max == 0 ? 0 : delta / max;
    final v = max;

    if (delta != 0) {
      if (max == r) {
        h = ((g - b) / delta) + (g < b ? 6 : 0);
      } else if (max == g) {
        h = (b - r) / delta + 2;
      } else {
        h = (r - g) / delta + 4;
      }
      h /= 6;
    }

    return 'HSV\n(${(h * 360).round()}, ${(s * 100).round()}%, ${(v * 100).round()}%)';
  }

  String _toCmyk(Color color) {
    final r = color.red / 255.0;
    final g = color.green / 255.0;
    final b = color.blue / 255.0;

    final k = 1 - math.max(math.max(r, g), b);
    final c = k == 1 ? 0 : (1 - r - k) / (1 - k);
    final m = k == 1 ? 0 : (1 - g - k) / (1 - k);
    final y = k == 1 ? 0 : (1 - b - k) / (1 - k);

    return 'CMYK\n(${(c * 100).round()}%, ${(m * 100).round()}%, ${(y * 100).round()}%, ${(k * 100).round()}%)';
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

class _EditColorBottomSheet extends StatefulWidget {
  final Color initialColor;
  final Function(Color) onColorChanged;

  const _EditColorBottomSheet({
    required this.initialColor,
    required this.onColorChanged,
  });

  @override
  State<_EditColorBottomSheet> createState() => _EditColorBottomSheetState();
}

class _EditColorBottomSheetState extends State<_EditColorBottomSheet> {
  late TextEditingController _hexController;
  late double _rValue;
  late double _gValue;
  late double _bValue;
  late Color _currentColor;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.initialColor;
    _rValue = _currentColor.red.toDouble();
    _gValue = _currentColor.green.toDouble();
    _bValue = _currentColor.blue.toDouble();
    _hexController = TextEditingController(text: _colorToHex(_currentColor));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  Color? _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      try {
        return Color(int.parse('FF$hex', radix: 16));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Color _getContrastColor(Color color) {
    // 计算颜色的亮度
    final luminance = (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
    // 如果亮度大于0.5，使用黑色文字，否则使用白色文字
    return luminance > 0.5 ? Colors.black87 : Colors.white;
  }

  void _updateColorFromHex() {
    if (_hexController.text.isEmpty) return;
    final color = _hexToColor(_hexController.text);
    if (color != null) {
      setState(() {
        _currentColor = color;
        _rValue = color.red.toDouble();
        _gValue = color.green.toDouble();
        _bValue = color.blue.toDouble();
      });
    }
  }

  void _updateColorFromRgb() {
    setState(() {
      _currentColor = Color.fromRGBO(
        _rValue.round(),
        _gValue.round(),
        _bValue.round(),
        1.0,
      );
      _hexController.text = _colorToHex(_currentColor);
    });
    widget.onColorChanged(_currentColor);
  }

  void _confirm() {
    widget.onColorChanged(_currentColor);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: Get.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Color',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[900],
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Center(
                      child: Container(
                        width: 120.w,
                        height: 120.w,
                        decoration: BoxDecoration(
                          color: _currentColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey[300]!, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: _currentColor.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      'HEX',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _hexController,
                      decoration: InputDecoration(
                        hintText: '#FF0000',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        prefixIcon: Icon(Icons.tag, size: 20.sp),
                      ),
                      onChanged: (_) => _updateColorFromHex(),
                    ),
                    SizedBox(height: 24.h),
                    // Red Slider
                    Row(
                      children: [
                        Text(
                          'R',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Slider(
                            value: _rValue,
                            min: 0,
                            max: 255,
                            divisions: 255,
                            activeColor: Colors.red,
                            inactiveColor: Colors.red.withOpacity(0.3),
                            onChanged: (value) {
                              setState(() {
                                _rValue = value;
                              });
                              _updateColorFromRgb();
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          _rValue.round().toString(),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Green Slider
                    Row(
                      children: [
                        Text(
                          'G',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Slider(
                            value: _gValue,
                            min: 0,
                            max: 255,
                            divisions: 255,
                            activeColor: Colors.green,
                            inactiveColor: Colors.green.withOpacity(0.3),
                            onChanged: (value) {
                              setState(() {
                                _gValue = value;
                              });
                              _updateColorFromRgb();
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          _gValue.round().toString(),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Blue Slider
                    Row(
                      children: [
                        Text(
                          'B',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Slider(
                            value: _bValue,
                            min: 0,
                            max: 255,
                            divisions: 255,
                            activeColor: Colors.blue,
                            inactiveColor: Colors.blue.withOpacity(0.3),
                            onChanged: (value) {
                              setState(() {
                                _bValue = value;
                              });
                              _updateColorFromRgb();
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          _bValue.round().toString(),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        ElevatedButton(
                          onPressed: _confirm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _currentColor,
                            foregroundColor: _getContrastColor(_currentColor),
                            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            'Confirm',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: _getContrastColor(_currentColor),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

