import 'package:get/get.dart';
import 'album_detail_logic.dart';

class AlbumDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AlbumDetailLogic());
  }
}

