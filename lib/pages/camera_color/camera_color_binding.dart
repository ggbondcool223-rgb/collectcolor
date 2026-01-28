import 'package:get/get.dart';
import 'camera_color_logic.dart';

class CameraColorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CameraColorLogic());
  }
}

