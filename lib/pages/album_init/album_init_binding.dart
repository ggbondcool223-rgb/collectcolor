import 'package:get/get.dart';

import 'album_init_logic.dart';

class AlbumInitBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      AlbumInitLogic(),
      permanent: true,
    );
  }
}
