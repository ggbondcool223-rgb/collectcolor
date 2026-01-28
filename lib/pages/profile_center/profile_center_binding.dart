import 'package:get/get.dart';
import 'profile_center_logic.dart';

class ProfileCenterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileCenterLogic());
  }
}

