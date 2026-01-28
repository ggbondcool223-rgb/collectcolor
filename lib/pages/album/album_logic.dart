import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'album_model.dart';
import '../home/home_model.dart';

class AlbumLogic extends GetxController {
  final RxList<AlbumPalette> palettes = <AlbumPalette>[].obs;
  final Rx<PermissionStatus> permissionStatus = PermissionStatus.denied.obs;
  final RxBool isLoading = false.obs;

  @override
  void onReady() {
    super.onReady();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    try {
      final photosStatus = await Permission.photos.status;
      
      final photoManagerStatus = await PhotoManager.requestPermissionExtend();
      
      PermissionStatus finalStatus;
      if (photoManagerStatus.isAuth) {
        if (photosStatus == PermissionStatus.granted) {
          finalStatus = PermissionStatus.granted;
        } else if (photosStatus == PermissionStatus.limited) {
          finalStatus = PermissionStatus.limited;
        } else {
          finalStatus = PermissionStatus.granted;
        }
      } else {
        finalStatus = photosStatus;
      }
      
      permissionStatus.value = finalStatus;
      permissionStatus.refresh();
      
      if (finalStatus == PermissionStatus.granted || finalStatus == PermissionStatus.limited) {
        await _loadAlbumImages();
      }
    } catch (e) {
      permissionStatus.value = PermissionStatus.denied;
      permissionStatus.refresh();
    }
  }

  Future<void> requestPermission() async {
    try {
      final photosStatus = await Permission.photos.request();
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      final photoManagerStatus = await PhotoManager.requestPermissionExtend();
      
      PermissionStatus finalStatus;
      if (photoManagerStatus.isAuth) {
        if (photosStatus == PermissionStatus.granted) {
          finalStatus = PermissionStatus.granted;
        } else if (photosStatus == PermissionStatus.limited) {
          finalStatus = PermissionStatus.limited;
        } else {
          finalStatus = PermissionStatus.granted;
        }
      } else {
        finalStatus = photosStatus;
      }
      
      permissionStatus.value = finalStatus;
      permissionStatus.refresh();
      
      if (finalStatus == PermissionStatus.granted || finalStatus == PermissionStatus.limited) {
        await _loadAlbumImages();
      } else if (finalStatus == PermissionStatus.permanentlyDenied) {
        _showPermissionDeniedDialog();
      }
    } catch (e) {
      permissionStatus.value = PermissionStatus.denied;
      permissionStatus.refresh();
    }
  }

  void _showPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Permission Required'),
        content: const Text('Please enable photo library permission in settings to access your photos'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> refreshPermission() async {
    await _checkPermission();
  }

  Future<void> _loadAlbumImages() async {
    try {
      isLoading.value = true;
      
      final permission = await PhotoManager.requestPermissionExtend();
      if (!permission.isAuth) {
        isLoading.value = false;
        return;
      }

      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        hasAll: true,
      );

      if (albums.isEmpty) {
        isLoading.value = false;
        return;
      }

      final List<AssetEntity> allAssets = [];
      
      for (final album in albums) {
        final assets = await album.getAssetListRange(
          start: 0,
          end: 1000,
        );
        allAssets.addAll(assets);
      }
      
      final List<AssetEntity> uniqueAssets = [];
      final Set<String> seenIds = {};
      for (final asset in allAssets) {
        if (!seenIds.contains(asset.id)) {
          seenIds.add(asset.id);
          uniqueAssets.add(asset);
        }
      }
      
      uniqueAssets.sort((a, b) => b.createDateTime.compareTo(a.createDateTime));

      final List<AlbumPalette> imagePalettes = [];
      for (int i = 0; i < uniqueAssets.length; i++) {
        final asset = uniqueAssets[i];
        final file = await asset.originFile;
        if (file != null && await file.exists()) {
          final colors = await _extractColorsFromImage(file);
          imagePalettes.add(
            AlbumPalette(
              id: asset.id,
              name: 'Image ${i + 1}',
              imagePath: file.path,
              swatches: colors,
            ),
          );
        }
      }

      palettes.value = imagePalettes;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
    }
  }

  void deletePalette(String id) {
    palettes.removeWhere((palette) => palette.id == id);
  }

  void editPalette(String id) {
  }

  Future<List<PaletteColor>> _extractColorsFromImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      
      final width = image.width;
      final height = image.height;
      
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) {
        image.dispose();
        return _getDefaultColors();
      }
      
      final positions = List.generate(5, (index) {
        final y = height / 6 * (index + 1);
        return Offset(width / 2, y);
      });
      
      final List<PaletteColor> colors = [];
      for (final position in positions) {
        final x = position.dx.toInt().clamp(0, width - 1);
        final y = position.dy.toInt().clamp(0, height - 1);
        
        final pixelIndex = (y * width + x) * 4;
        final r = byteData.getUint8(pixelIndex);
        final g = byteData.getUint8(pixelIndex + 1);
        final b = byteData.getUint8(pixelIndex + 2);
        final a = byteData.getUint8(pixelIndex + 3);
        
        final color = (a << 24) | (r << 16) | (g << 8) | b;
        colors.add(PaletteColor(color: color));
      }
      
      image.dispose();
      return colors;
    } catch (e) {
      return _getDefaultColors();
    }
  }

  List<PaletteColor> _getDefaultColors() {
    return [
      PaletteColor(color: 0xFF9E9E9E),
      PaletteColor(color: 0xFF9E9E9E),
      PaletteColor(color: 0xFF9E9E9E),
      PaletteColor(color: 0xFF9E9E9E),
      PaletteColor(color: 0xFF9E9E9E),
    ];
  }

  @override
  void onClose() {
    super.onClose();
  }
}

