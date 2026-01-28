import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

/// 权限管理服务
/// 用于在应用启动时自动请求必要的权限
class PermissionService extends GetxService {
  static PermissionService get to => Get.find();

  // 权限状态
  final Rx<PermissionStatus> cameraPermissionStatus = PermissionStatus.denied.obs;
  final Rx<PermissionStatus> photosPermissionStatus = PermissionStatus.denied.obs;

  @override
  void onInit() {
    super.onInit();
    // 延迟检查权限状态，避免阻塞启动
    Future.delayed(const Duration(milliseconds: 100), () {
    checkAllPermissions();
    });
  }

  /// 检查所有权限状态
  Future<void> checkAllPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status.timeout(
        const Duration(seconds: 2),
        onTimeout: () => PermissionStatus.denied,
      );
      final photosStatus = await Permission.photos.status.timeout(
        const Duration(seconds: 2),
        onTimeout: () => PermissionStatus.denied,
      );
      cameraPermissionStatus.value = cameraStatus;
      photosPermissionStatus.value = photosStatus;
    } catch (e) {
      print('Permission check error: $e');
      cameraPermissionStatus.value = PermissionStatus.denied;
      photosPermissionStatus.value = PermissionStatus.denied;
    }
  }

  /// 自动请求所有必要权限
  /// 只在权限未授权时请求，避免重复弹窗
  Future<void> requestAllPermissionsIfNeeded() async {
    try {
      // 检查相机权限，添加超时处理
      final cameraStatus = await Permission.camera.status.timeout(
        const Duration(seconds: 2),
        onTimeout: () => PermissionStatus.denied,
      );
      if (cameraStatus == PermissionStatus.denied) {
        await Permission.camera.request().timeout(
          const Duration(seconds: 3),
          onTimeout: () => PermissionStatus.denied,
        );
        await Future.delayed(const Duration(milliseconds: 300));
      }

      // 检查相册权限，添加超时处理
      final photosStatus = await Permission.photos.status.timeout(
        const Duration(seconds: 2),
        onTimeout: () => PermissionStatus.denied,
      );
      if (photosStatus == PermissionStatus.denied) {
        await Permission.photos.request().timeout(
          const Duration(seconds: 3),
          onTimeout: () => PermissionStatus.denied,
        );
        await Future.delayed(const Duration(milliseconds: 300));
      }

      // 更新权限状态
      await checkAllPermissions();
    } catch (e) {
      print('Auto request permissions error: $e');
    }
  }

  /// 请求相机权限
  Future<PermissionStatus> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      cameraPermissionStatus.value = status;
      return status;
    } catch (e) {
      print('Request camera permission error: $e');
      return PermissionStatus.denied;
    }
  }

  /// 请求相册权限
  Future<PermissionStatus> requestPhotosPermission() async {
    try {
      final status = await Permission.photos.request();
      photosPermissionStatus.value = status;
      return status;
    } catch (e) {
      print('Request photos permission error: $e');
      return PermissionStatus.denied;
    }
  }

  /// 一键请求所有权限
  Future<void> requestAllPermissions() async {
    try {
      await requestCameraPermission();
      await Future.delayed(const Duration(milliseconds: 500));
      await requestPhotosPermission();
      await checkAllPermissions();
    } catch (e) {
      print('Request all permissions error: $e');
    }
  }
}

