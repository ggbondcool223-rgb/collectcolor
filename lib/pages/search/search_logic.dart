import 'package:get/get.dart';
import 'search_model.dart';
import '../inspiration/inspiration_model.dart';
import '../inspiration/inspiration_logic.dart';
import '../../services/database_service.dart';

class SearchLogic extends GetxController {
  final RxString searchKeyword = ''.obs;
  final RxList<InspirationPalette> searchResults = <InspirationPalette>[].obs;
  final RxList<String> hotSearches = <String>[].obs;
  final RxList<SearchHistoryItem> searchHistory = <SearchHistoryItem>[].obs;
  final RxBool isSearching = false.obs;

  @override
  void onReady() {
    super.onReady();
    _initHotSearches();
    _loadSearchHistory();
  }

  void _initHotSearches() {
    hotSearches.value = [
      '彩',
      '金',
      '银',
      '红',
      '黄',
      '蓝',
      '绿',
      '青',
      '粉',
      '紫',
      '黑',
      '白',
      '瓶',
      '玉',
      '石',
      '图',
      '花',
      '盒',
    ];
  }

  Future<void> _loadSearchHistory() async {
    try {
      final dbService = DatabaseService.to;
      final data = await dbService.getAllSearchHistory();
      
      searchHistory.value = data.map((item) {
        return SearchHistoryItem(
          id: item['id'] as String,
          keyword: item['keyword'] as String,
          searchTime: DateTime.fromMillisecondsSinceEpoch(item['search_time'] as int),
        );
      }).toList();
    } catch (e) {
      searchHistory.value = [];
    }
  }

  void onSearchChanged(String value) {
    searchKeyword.value = value;
    if (value.isEmpty) {
      searchResults.clear();
      isSearching.value = false;
    }
  }

  void performSearch(String keyword) {
    if (keyword.trim().isEmpty) return;

    isSearching.value = true;
    searchKeyword.value = keyword.trim();

    final inspirationLogic = Get.find<InspirationLogic>();
    final allPalettes = inspirationLogic.allPalettes;

    final results = allPalettes.where((palette) {
      final titleMatch = palette.title.contains(keyword);
      final descMatch = palette.description.contains(keyword);
      return titleMatch || descMatch;
    }).toList();

    searchResults.value = results;
    isSearching.value = false;

    _addToHistory(keyword);
  }

  Future<void> _addToHistory(String keyword) async {
    try {
      final dbService = DatabaseService.to;
      await dbService.insertSearchHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        keyword: keyword,
        searchTime: DateTime.now(),
      );
      
      await _loadSearchHistory();
    } catch (e) {
    }
  }

  void clearSearch() {
    searchKeyword.value = '';
    searchResults.clear();
    isSearching.value = false;
  }

  Future<void> clearHistory() async {
    try {
      final dbService = DatabaseService.to;
      await dbService.clearSearchHistory();
      searchHistory.clear();
    } catch (e) {
    }
  }

  Future<void> deleteHistoryItem(String id) async {
    try {
      final dbService = DatabaseService.to;
      await dbService.deleteSearchHistory(id);
      searchHistory.removeWhere((item) => item.id == id);
    } catch (e) {
    }
  }

  void onHotSearchTap(String keyword) {
    searchKeyword.value = keyword;
    performSearch(keyword);
  }

  void onHistoryTap(String keyword) {
    searchKeyword.value = keyword;
    performSearch(keyword);
  }
  
  void setSearchKeyword(String keyword) {
    searchKeyword.value = keyword;
  }

  @override
  void onClose() {
    super.onClose();
  }
}

