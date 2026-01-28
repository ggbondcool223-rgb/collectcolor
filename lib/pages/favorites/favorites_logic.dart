import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../color_detail/color_detail_model.dart';
import '../../services/favorite_service.dart';

class FavoritesLogic extends GetxController {
  final FavoriteService favoriteService = Get.find<FavoriteService>();
  final RxList<ColorDetail> favorites = <ColorDetail>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    favorites.value = await favoriteService.getAllFavorites();
    isLoading.value = false;
  }

  Future<void> refreshFavorites() async {
    await loadFavorites();
  }

  void navigateToColorDetail(ColorDetail colorDetail) {
    final colorDetailWithSource = ColorDetail(
      id: colorDetail.id,
      name: colorDetail.name,
      colors: colorDetail.colors,
      source: ColorDetailSource.favorites,
      sourceId: colorDetail.id,
    );
    Get.toNamed('/color_detail', arguments: colorDetailWithSource);
  }

  Future<void> removeFavorite(String id) async {
    await favoriteService.removeFavorite(id);
    await loadFavorites();
    Get.snackbar(
      'Removed',
      'Color palette has been removed from favorites',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.black87,
      colorText: Colors.white,
    );
  }
}

