import 'package:get/get.dart';
import 'inspiration_logic.dart';

class InspirationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => InspirationLogic());
  }
}

