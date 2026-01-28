import 'package:get/get.dart';
import 'color_detail_logic.dart';

class ColorDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ColorDetailLogic());
  }
}

