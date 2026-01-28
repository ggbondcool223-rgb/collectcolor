import 'package:get/get.dart';
import 'terms_of_service_logic.dart';

class TermsOfServiceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TermsOfServiceLogic());
  }
}

