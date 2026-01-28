import 'package:get/get.dart';
import 'home_model.dart';
import '../../services/database_service.dart';

class HomeLogic extends GetxController {
  final RxList<ColorPalette> palettes = <ColorPalette>[].obs;
  final RxInt currentTabIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    loadPalettes();
  }

  Future<void> loadPalettes() async {
    try {
      final dbService = DatabaseService.to;
      final data = await dbService.getAllExclusivePalettes();
      
      if (data.isEmpty) {
        _initPalettes();
        await _saveDefaultPalettes();
      } else {
        final nameMapping = {
          '云端梦境': 'Cloud Dreams',
          '时光琥珀': 'Time Amber',
          '暮色余晖': 'Twilight Glow',
          '晨曦微光': 'Dawn Light',
          '深海蓝调': 'Deep Sea Blue',
          '樱花粉雪': 'Cherry Blossom Pink',
          '森林绿意': 'Forest Green',
          '紫罗兰夜': 'Violet Night',
          '极简灰调': 'Minimal Gray',
          '暖阳橙光': 'Warm Sunshine Orange',
        };
        
        bool needsUpdate = false;
        final updatedPalettes = data.map((item) {
          final oldName = item['name'] as String;
          final newName = nameMapping[oldName] ?? oldName;
          
          if (newName != oldName) {
            needsUpdate = true;
          }
          
          return ColorPalette(
            id: item['id'] as String,
            name: newName,
            gradientColors: (item['gradient_colors'] as String).split(',').map((e) => int.parse(e)).toList(),
            swatches: (item['swatches'] as String).split(',').map((e) => PaletteColor(color: int.parse(e))).toList(),
          );
        }).toList();
        
        palettes.value = updatedPalettes;
        
        if (needsUpdate) {
          await _updatePaletteNames(data, nameMapping);
        }
      }
    } catch (e) {
      _initPalettes();
    }
  }
  
  Future<void> _updatePaletteNames(List<Map<String, dynamic>> data, Map<String, String> nameMapping) async {
    try {
      final dbService = DatabaseService.to;
      for (var item in data) {
        final oldName = item['name'] as String;
        final newName = nameMapping[oldName];
        if (newName != null && newName != oldName) {
          await dbService.insertExclusivePalette(
            id: item['id'] as String,
            name: newName,
            gradientColors: (item['gradient_colors'] as String).split(',').map((e) => int.parse(e)).toList(),
            swatches: (item['swatches'] as String).split(',').map((e) => int.parse(e)).toList(),
          );
        }
      }
    } catch (e) {
    }
  }

  Future<void> _saveDefaultPalettes() async {
    try {
      final dbService = DatabaseService.to;
      for (var palette in palettes) {
        await dbService.insertExclusivePalette(
          id: palette.id,
          name: palette.name,
          gradientColors: palette.gradientColors,
          swatches: palette.swatches.map((swatch) => swatch.color).toList(),
        );
      }
    } catch (e) {
    }
  }

  void _initPalettes() {
    palettes.value = [
      ColorPalette(
        id: '1',
        name: 'Cloud Dreams',
        gradientColors: [
          0xFFE0F2F1,
          0xFFB2DFDB,
          0xFF80CBC4,
          0xFF4DB6AC,
        ],
        swatches: [
          PaletteColor(color: 0xFFFFFFFF),
          PaletteColor(color: 0xFF546E7A),
          PaletteColor(color: 0xFFB2DFDB),
          PaletteColor(color: 0xFFE0F2F1),
          PaletteColor(color: 0xFFFFF9C4),
        ],
      ),
      ColorPalette(
        id: '2',
        name: 'Time Amber',
        gradientColors: [
          0xFFF5F5DC,
          0xFFE6D5B8,
          0xFFD4A574,
          0xFFC19A6B,
        ],
        swatches: [
          PaletteColor(color: 0xFFFFFFFF),
          PaletteColor(color: 0xFFE6D5B8),
          PaletteColor(color: 0xFFD7CCC8),
          PaletteColor(color: 0xFF9E9E9E),
          PaletteColor(color: 0xFFBCAAA4),
        ],
      ),
      ColorPalette(
        id: '3',
        name: 'Twilight Glow',
        gradientColors: [
          0xFF6B4423,
          0xFF8B4513,
          0xFFA0522D,
          0xFF8B0000,
        ],
        swatches: [
          PaletteColor(color: 0xFF8B0000),
          PaletteColor(color: 0xFF6B4423),
          PaletteColor(color: 0xFFFFB6C1),
          PaletteColor(color: 0xFFFF1493),
          PaletteColor(color: 0xFFFFC0CB),
        ],
      ),
      ColorPalette(
        id: '4',
        name: 'Dawn Light',
        gradientColors: [
          0xFFFFF8E1,
          0xFFFFE082,
          0xFFFFD54F,
          0xFFFFCA28,
        ],
        swatches: [
          PaletteColor(color: 0xFFFFF8E1),
          PaletteColor(color: 0xFFFFE082),
          PaletteColor(color: 0xFFFFD54F),
          PaletteColor(color: 0xFFFFCA28),
          PaletteColor(color: 0xFFFFB300),
        ],
      ),
      ColorPalette(
        id: '5',
        name: 'Deep Sea Blue',
        gradientColors: [
          0xFFE3F2FD,
          0xFF90CAF9,
          0xFF42A5F5,
          0xFF1E88E5,
        ],
        swatches: [
          PaletteColor(color: 0xFFE3F2FD),
          PaletteColor(color: 0xFF90CAF9),
          PaletteColor(color: 0xFF42A5F5),
          PaletteColor(color: 0xFF1E88E5),
          PaletteColor(color: 0xFF1565C0),
        ],
      ),
      ColorPalette(
        id: '6',
        name: 'Cherry Blossom Pink',
        gradientColors: [
          0xFFFCE4EC,
          0xFFF8BBD0,
          0xFFF48FB1,
          0xFFEC407A,
        ],
        swatches: [
          PaletteColor(color: 0xFFFCE4EC),
          PaletteColor(color: 0xFFF8BBD0),
          PaletteColor(color: 0xFFF48FB1),
          PaletteColor(color: 0xFFEC407A),
          PaletteColor(color: 0xFFC2185B),
        ],
      ),
      ColorPalette(
        id: '7',
        name: 'Forest Green',
        gradientColors: [
          0xFFE8F5E9,
          0xFFC8E6C9,
          0xFF81C784,
          0xFF4CAF50,
        ],
        swatches: [
          PaletteColor(color: 0xFFE8F5E9),
          PaletteColor(color: 0xFFC8E6C9),
          PaletteColor(color: 0xFF81C784),
          PaletteColor(color: 0xFF4CAF50),
          PaletteColor(color: 0xFF2E7D32),
        ],
      ),
      ColorPalette(
        id: '8',
        name: 'Violet Night',
        gradientColors: [
          0xFFF3E5F5,
          0xFFE1BEE7,
          0xFFCE93D8,
          0xFFBA68C8,
        ],
        swatches: [
          PaletteColor(color: 0xFFF3E5F5),
          PaletteColor(color: 0xFFE1BEE7),
          PaletteColor(color: 0xFFCE93D8),
          PaletteColor(color: 0xFFBA68C8),
          PaletteColor(color: 0xFF9C27B0),
        ],
      ),
      ColorPalette(
        id: '9',
        name: 'Minimal Gray',
        gradientColors: [
          0xFFFAFAFA,
          0xFFF5F5F5,
          0xFFEEEEEE,
          0xFFE0E0E0,
        ],
        swatches: [
          PaletteColor(color: 0xFFFFFFFF),
          PaletteColor(color: 0xFFFAFAFA),
          PaletteColor(color: 0xFFE0E0E0),
          PaletteColor(color: 0xFF9E9E9E),
          PaletteColor(color: 0xFF424242),
        ],
      ),
      ColorPalette(
        id: '10',
        name: 'Warm Sunshine Orange',
        gradientColors: [
          0xFFFFF3E0,
          0xFFFFE0B2,
          0xFFFFCC80,
          0xFFFFB74D,
        ],
        swatches: [
          PaletteColor(color: 0xFFFFF3E0),
          PaletteColor(color: 0xFFFFE0B2),
          PaletteColor(color: 0xFFFFCC80),
          PaletteColor(color: 0xFFFFB74D),
          PaletteColor(color: 0xFFFF9800),
        ],
      ),
    ];
  }

  void deletePalette(String id) {
    palettes.removeWhere((palette) => palette.id == id);
  }

  void editPalette(String id) {
  }

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  @override
  void onClose() {
    super.onClose();
  }
}

