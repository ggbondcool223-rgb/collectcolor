import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../profile/profile_logic.dart';

class ProfileCenterLogic extends GetxController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final RxString avatarPath = ''.obs;
  final ImagePicker _imagePicker = ImagePicker();
  final GetStorage _storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  void _loadProfile() {
    // 加载保存的用户信息
    final savedName = _storage.read('user_name') ?? '';
    final savedBio = _storage.read('user_bio') ?? '';
    final savedAvatar = _storage.read('user_avatar') ?? '';

    if (savedName.isEmpty) {
      final random = Random();
      final randomNumber = random.nextInt(10000).toString().padLeft(4, '0');
      nameController.text = 'user$randomNumber';
    } else {
      nameController.text = savedName;
    }

    bioController.text = savedBio;
    avatarPath.value = savedAvatar;
  }

  Future<void> pickAvatar() async {
    try {
      // 检查相册权限
      final photosStatus = await Permission.photos.status;
      
      if (photosStatus.isDenied) {
        // 请求权限
        final requestResult = await Permission.photos.request();
        if (requestResult.isDenied) {
          Get.snackbar(
            'Tip',
            'Photo library permission required to select image',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
          );
          return;
        }
      }
      
      if (photosStatus.isPermanentlyDenied) {
        Get.dialog(
          AlertDialog(
            title: Text('Photo Library Permission Required'),
            content: Text('Please enable photo library permission in settings'),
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

      // 选择图片
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          Get.snackbar(
            'Timeout',
            'Image selection timeout, please try again',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
          );
          return null;
        },
      );

      if (image != null) {
        avatarPath.value = image.path;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to select image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void saveProfile() {
    final name = nameController.text.trim();
    final bio = bioController.text.trim();

    if (name.isEmpty) {
      Get.snackbar(
        'Tip',
        'Please enter name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    // 保存到本地存储
    _storage.write('user_name', name);
    _storage.write('user_bio', bio);
    _storage.write('user_avatar', avatarPath.value);

    // 更新 ProfileLogic 中的用户信息
    final profileLogic = Get.find<ProfileLogic>();
    profileLogic.userName.value = name;
    profileLogic.userBio.value = bio;
    profileLogic.userAvatar.value = avatarPath.value;

    // 返回上一页
    Get.back();
    
    // 显示成功提示
    Future.delayed(const Duration(milliseconds: 300), () {
      Get.snackbar(
        'Success',
        'Saved successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    });
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    super.onClose();
  }
}

