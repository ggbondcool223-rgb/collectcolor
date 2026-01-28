import 'package:get/get.dart';
import 'dart:convert';
import '../pages/color_detail/color_detail_model.dart';
import 'database_service.dart';

class FavoriteService extends GetxService {
  static FavoriteService get to => Get.find();
  
  final RxList<String> favoriteIds = <String>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    // 延迟加载收藏列表，避免阻塞初始化
    Future.delayed(const Duration(milliseconds: 100), () {
      _loadFavorites();
    });
  }
  
  Future<void> _loadFavorites() async {
    try {
      final dbService = DatabaseService.to;
      final data = await dbService.getAllFavorites();
      favoriteIds.value = data.map((item) => item['color_detail_id'] as String).toList();
    } catch (e) {
      print('Load favorites error: $e');
      favoriteIds.value = <String>[];
    }
  }
  
  Future<bool> isFavorite(String id) async {
    try {
      final dbService = DatabaseService.to;
      return await dbService.isFavorite(id);
    } catch (e) {
      print('Check favorite error: $e');
      return favoriteIds.contains(id);
    }
  }
  
  Future<void> addFavorite(ColorDetail colorDetail) async {
    if (favoriteIds.contains(colorDetail.id)) return;
    
    try {
      final dbService = DatabaseService.to;
      final colorDetailData = jsonEncode({
        'id': colorDetail.id,
        'name': colorDetail.name,
        'colors': colorDetail.colors.map((color) => {
          'id': color.id,
          'name': color.name,
          'gradientColors': color.gradientColors,
          'mainColor': color.mainColor,
        }).toList(),
      });
      
      await dbService.insertFavorite(
        id: colorDetail.id,
        colorDetailId: colorDetail.id,
        colorDetailName: colorDetail.name,
        colorDetailData: colorDetailData,
      );
      
      favoriteIds.add(colorDetail.id);
    } catch (e) {
      print('Add favorite error: $e');
    }
  }
  
  Future<void> removeFavorite(String id) async {
    try {
      final dbService = DatabaseService.to;
      await dbService.deleteFavorite(id);
      favoriteIds.remove(id);
    } catch (e) {
      print('Remove favorite error: $e');
    }
  }
  
  Future<void> toggleFavorite(ColorDetail colorDetail) async {
    if (await isFavorite(colorDetail.id)) {
      await removeFavorite(colorDetail.id);
    } else {
      await addFavorite(colorDetail);
    }
  }
  
  Future<List<ColorDetail>> getAllFavorites() async {
    try {
      final dbService = DatabaseService.to;
      final data = await dbService.getAllFavorites();
      
      return data.map((item) {
        final colorDetailData = jsonDecode(item['color_detail_data'] as String);
        return ColorDetail(
          id: colorDetailData['id'] as String,
          name: colorDetailData['name'] as String,
          colors: (colorDetailData['colors'] as List<dynamic>).map((colorData) {
            return ColorItem(
              id: colorData['id'] as String,
              name: colorData['name'] as String,
              gradientColors: (colorData['gradientColors'] as List<dynamic>).cast<int>(),
              mainColor: colorData['mainColor'] as int,
            );
          }).toList(),
        );
      }).toList();
    } catch (e) {
      print('Get all favorites error: $e');
      return [];
    }
  }
}

