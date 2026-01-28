import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

class ProfileLogic extends GetxController {
  final RxBool colorPrefixEnabled = true.obs;

  final RxString userName = 'Color Assistant'.obs;
  final RxString userAvatar = ''.obs;
  final RxString userBio = 'Your exclusive color assistant'.obs;
  
  final GetStorage _storage = GetStorage();

  // 权限状态
  final Rx<PermissionStatus> cameraPermissionStatus = PermissionStatus.denied.obs;
  final Rx<PermissionStatus> photosPermissionStatus = PermissionStatus.denied.obs;

  void login() {
  }

  void viewPrivileges() {
  }

  void openUserManual() {
    Get.toNamed('/manual');
  }

  void backupRestore() {
  }

  void shareApp() {
  }

  void receiveColorCard() {
  }

  void openOfficialGroup() {
  }

  void sendFeedback() {
    Get.toNamed('/feedback');
  }

  void openOfficialWeibo() {
  }

  void openOfficialWebsite() {
  }

  void openPrivacyPolicy() {
    Get.toNamed('/privacy_policy');
  }

  void openTermsOfService() {
    Get.toNamed('/terms_of_service');
  }

  // 切换色值前缀开关
  void toggleColorPrefix(bool value) {
    colorPrefixEnabled.value = value;
  }

  // 更新灵感色卡
  void updateInspirationCards() {
    // TODO: 实现更新灵感色卡的逻辑
    Get.snackbar(
      '提示',
      '正在更新灵感色卡...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // 选择语言
  void selectLanguage() {
    // TODO: 实现语言选择逻辑
    Get.snackbar(
      '提示',
      '语言设置功能开发中',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
    // 页面初始化时检查权限
    Future.delayed(const Duration(milliseconds: 300), () {
      _checkAllPermissions();
    });
  }

  void _loadUserProfile() {
    // 从本地存储加载用户信息
    final savedName = _storage.read('user_name');
    final savedBio = _storage.read('user_bio');
    final savedAvatar = _storage.read('user_avatar');

    if (savedName != null && savedName.isNotEmpty) {
      userName.value = savedName;
    } else {
      final random = Random();
      final randomNumber = random.nextInt(10000).toString().padLeft(4, '0');
      userName.value = 'user$randomNumber';
      _storage.write('user_name', userName.value);
    }

    if (savedBio != null && savedBio.isNotEmpty) {
      userBio.value = savedBio;
    }

    if (savedAvatar != null && savedAvatar.isNotEmpty) {
      userAvatar.value = savedAvatar;
    }
  }

  void openProfileCenter() {
    Get.toNamed('/profile_center')?.then((_) {
      _loadUserProfile();
    });
  }

  @override
  void onReady() {
    super.onReady();
    // 页面准备好后再次检查权限状态
    _checkAllPermissions();
  }

  // 检查所有权限状态
  Future<void> _checkAllPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      
      final photosStatusHandler = await Permission.photos.status;
      
      PermissionStatus finalPhotosStatus;
      try {
        final permissionManager = await PhotoManager.requestPermissionExtend();
        
        if (permissionManager.isAuth) {
          finalPhotosStatus = PermissionStatus.granted;
        } else if (photosStatusHandler == PermissionStatus.permanentlyDenied) {
          finalPhotosStatus = PermissionStatus.permanentlyDenied;
        } else {
          finalPhotosStatus = PermissionStatus.denied;
        }
      } catch (e) {
        finalPhotosStatus = photosStatusHandler;
      }
      
      cameraPermissionStatus.value = cameraStatus;
      photosPermissionStatus.value = finalPhotosStatus;
      
      cameraPermissionStatus.refresh();
      photosPermissionStatus.refresh();
      
      await Future.delayed(const Duration(milliseconds: 100));
      
      final cameraStatus2 = await Permission.camera.status;
      if (cameraStatus2 != cameraStatus) {
        cameraPermissionStatus.value = cameraStatus2;
        cameraPermissionStatus.refresh();
      }
    } catch (e) {
      try {
        final cameraStatus = await Permission.camera.status;
        final photosStatus = await Permission.photos.status;
        cameraPermissionStatus.value = cameraStatus;
        photosPermissionStatus.value = photosStatus;
        cameraPermissionStatus.refresh();
        photosPermissionStatus.refresh();
      } catch (e2) {
      }
    }
  }

  // 请求相机权限
  Future<void> requestCameraPermission() async {
    try {
      final currentStatus = await Permission.camera.status;
      
      if (currentStatus == PermissionStatus.granted || currentStatus == PermissionStatus.limited) {
        cameraPermissionStatus.value = currentStatus;
        cameraPermissionStatus.refresh();
        Get.snackbar(
          'Tip',
          'Camera permission granted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
        return;
      }
      
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        cameraPermissionStatus.value = currentStatus;
        cameraPermissionStatus.refresh();
        _showPermissionDeniedDialog('Camera');
        return;
      }
      
      final status = await Permission.camera.request();
      
      final finalStatus = await Permission.camera.status;
      
      cameraPermissionStatus.value = finalStatus;
      cameraPermissionStatus.refresh();
      
      if (finalStatus == PermissionStatus.granted || finalStatus == PermissionStatus.limited) {
        Get.snackbar(
          'Success',
          'Camera permission granted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else if (finalStatus == PermissionStatus.denied) {
        Get.snackbar(
          'Tip',
          'Camera permission denied',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else if (finalStatus == PermissionStatus.permanentlyDenied) {
        _showPermissionDeniedDialog('Camera');
      }
    } catch (e) {
      try {
        final status = await Permission.camera.status;
        cameraPermissionStatus.value = status;
        cameraPermissionStatus.refresh();
      } catch (e2) {
      }
      Get.snackbar(
        'Error',
        'Error requesting camera permission',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  // 请求相册权限
  Future<void> requestPhotosPermission() async {
    try {
      final currentStatus = await Permission.photos.status;
      
      if (currentStatus == PermissionStatus.granted || currentStatus == PermissionStatus.limited) {
        photosPermissionStatus.value = currentStatus;
        photosPermissionStatus.refresh();
        Get.snackbar(
          'Tip',
          'Photo library permission granted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
        return;
      }
      
      if (currentStatus == PermissionStatus.permanentlyDenied) {
        photosPermissionStatus.value = currentStatus;
        photosPermissionStatus.refresh();
        _showPermissionDeniedDialog('Photo Library');
        return;
      }
      
      final status = await Permission.photos.request();
      
      final finalStatus = await Permission.photos.status;
      
      photosPermissionStatus.value = finalStatus;
      photosPermissionStatus.refresh();
      
      if (finalStatus == PermissionStatus.granted || finalStatus == PermissionStatus.limited) {
        Get.snackbar(
          'Success',
          'Photo library permission granted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else if (finalStatus == PermissionStatus.denied) {
        Get.snackbar(
          'Tip',
          'Photo library permission denied',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else if (finalStatus == PermissionStatus.permanentlyDenied) {
        _showPermissionDeniedDialog('Photo Library');
      }
    } catch (e) {
      try {
        final status = await Permission.photos.status;
        photosPermissionStatus.value = status;
        photosPermissionStatus.refresh();
      } catch (e2) {
      }
      Get.snackbar(
        'Error',
        'Error requesting photo library permission',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  // 显示权限被拒绝对话框
  void _showPermissionDeniedDialog(String permissionName) {
    Get.dialog(
      AlertDialog(
        title: Text('${permissionName} Permission Required'),
        content: Text('Please enable ${permissionName} permission in settings'),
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

  Future<void> refreshPermissions() async {
    await _checkAllPermissions();
  }

  // 一键授权所有权限（相机和相册）
  Future<void> requestAllPermissions() async {
    try {
      // 先检查当前状态
      final cameraStatus = await Permission.camera.status;
      final photosStatus = await Permission.photos.status;

      if ((cameraStatus == PermissionStatus.granted) &&
          (photosStatus == PermissionStatus.granted ||
              photosStatus == PermissionStatus.limited)) {
        Get.snackbar(
          'Tip',
          'All permissions granted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blue.withOpacity(0.8),
          colorText: Colors.white,
        );
        await _checkAllPermissions();
        return;
      }

      Get.snackbar(
        'Tip',
        'Requesting permissions...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );

      if (cameraStatus != PermissionStatus.granted &&
          cameraStatus != PermissionStatus.permanentlyDenied) {
        await requestCameraPermission();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      if (photosStatus != PermissionStatus.granted &&
          photosStatus != PermissionStatus.limited &&
          photosStatus != PermissionStatus.permanentlyDenied) {
        await requestPhotosPermission();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      await _checkAllPermissions();

      final finalCameraStatus = cameraPermissionStatus.value;
      final finalPhotosStatus = photosPermissionStatus.value;

      final cameraGranted =
          finalCameraStatus == PermissionStatus.granted;
      final photosGranted = finalPhotosStatus == PermissionStatus.granted ||
          finalPhotosStatus == PermissionStatus.limited;

      if (cameraGranted && photosGranted) {
        Get.snackbar(
          'Success',
          'All permissions granted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else if (cameraGranted || photosGranted) {
        Get.snackbar(
          'Partial Success',
          'Some permissions granted, please check unauthorized permissions',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Tip',
          'Permission request completed, please check permission status',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        '请求权限时发生错误',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  // 获取权限状态文本
  String getPermissionStatusText(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Denied';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently Denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      default:
        return 'Unknown';
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}

