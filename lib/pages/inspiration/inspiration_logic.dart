import 'package:get/get.dart';
import 'inspiration_model.dart';
import '../../services/database_service.dart';

class InspirationLogic extends GetxController {
  final RxList<InspirationCategory> categories = <InspirationCategory>[].obs;
  final RxList<InspirationPalette> allPalettes = <InspirationPalette>[].obs;
  final RxList<InspirationPalette> userPublishedPalettes = <InspirationPalette>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initCategories();
  }

  @override
  void onReady() {
    super.onReady();
    loadUserPublishedPalettes();
  }
  
  Future<void> loadUserPublishedPalettes() async {
    try {
      final dbService = DatabaseService.to;
      final data = await dbService.getAllUserPublishedPalettes();
      
      userPublishedPalettes.value = data.map((item) {
        return InspirationPalette(
          id: item['id'] as String,
          title: item['title'] as String,
          description: item['description'] as String? ?? '',
          topBarColor: item['top_bar_color'] as int,
          backgroundColor: item['background_color'] as int,
          accentColor: item['accent_color'] as int,
          lineColors: (item['line_colors'] as String).split(',').map((e) => int.parse(e)).toList(),
        );
      }).toList();
      
      _flattenPalettes();
    } catch (e) {
      _flattenPalettes();
    }
  }

  void _flattenPalettes() {
    final List<InspirationPalette> palettes = [];
    palettes.addAll(userPublishedPalettes);
    for (var category in categories) {
      palettes.addAll(category.palettes);
    }
    allPalettes.value = palettes;
  }

  void refreshPalettes() {
    _flattenPalettes();
  }

  Future<void> addUserPublishedPalette(InspirationPalette palette) async {
    try {
      final dbService = DatabaseService.to;
      await dbService.insertUserPublishedPalette(
        id: palette.id,
        title: palette.title,
        description: palette.description,
        topBarColor: palette.topBarColor,
        backgroundColor: palette.backgroundColor,
        accentColor: palette.accentColor,
        lineColors: palette.lineColors,
      );
      
      await loadUserPublishedPalettes();
    } catch (e) {
      await loadUserPublishedPalettes();
    }
  }

  void _initCategories() {
    categories.value = [
      InspirationCategory(
        id: '1',
        name: 'App Color Schemes',
        count: 25,
        palettes: [
          InspirationPalette(
            id: '1-1',
            title: 'Passionate Fire',
            description: 'Warm and vibrant red tones, perfect for expressing passion and energy',
            topBarColor: 0xFFFF0000,
            backgroundColor: 0xFFFFE0E0,
            accentColor: 0xFFFF0000,
            lineColors: [0xFFFF6600, 0xFFFF6600, 0xFFFF6600, 0xFFFF6600],
          ),
          InspirationPalette(
            id: '1-2',
            title: 'Sky Blue',
            description: 'Fresh and elegant blue tones, bringing tranquility and comfort',
            topBarColor: 0xFF87CEEB,
            backgroundColor: 0xFF4169E1,
            accentColor: 0xFF87CEEB,
            lineColors: [0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB],
          ),
        ],
      ),
      InspirationCategory(
        id: '2',
        name: 'Western Oil Paintings',
        count: 217,
        hasViewMore: true,
        isLocked: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '2-1',
            title: 'Classic Charm',
            description: 'Deep brown-green tones showcasing the rich texture of classical oil paintings',
            topBarColor: 0xFF8B4513,
            backgroundColor: 0xFF2F4F2F,
            accentColor: 0xFFF5DEB3,
            lineColors: [0xFFF5DEB3, 0xFFF5DEB3, 0xFFF5DEB3, 0xFFF5DEB3],
          ),
          InspirationPalette(
            id: '2-2',
            title: 'Night Light',
            description: 'Deep dark tones paired with warm orange, creating a mysterious atmosphere',
            topBarColor: 0xFF654321,
            backgroundColor: 0xFF2F2F2F,
            accentColor: 0xFFFF6600,
            lineColors: [0xFFFFA500, 0xFFFFA500, 0xFFFFA500, 0xFFFFA500],
          ),
        ],
      ),
      InspirationCategory(
        id: '3',
        name: 'Everything',
        count: 300,
        hasViewMore: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '3-1',
            title: 'Minimalism',
            description: 'Classic combination of black, white and gray, simple yet powerful',
            topBarColor: 0xFF2F2F2F,
            backgroundColor: 0xFFE0E0E0,
            accentColor: 0xFF000000,
            lineColors: [0xFFFF0000, 0xFFFF0000, 0xFFFF0000, 0xFFFF0000],
          ),
          InspirationPalette(
            id: '3-2',
            title: 'Modern City',
            description: 'Gray-blue tones showing the calmness and rationality of urban life',
            topBarColor: 0xFF2F2F2F,
            backgroundColor: 0xFFD3D3D3,
            accentColor: 0xFF4682B4,
            lineColors: [0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB],
          ),
        ],
      ),
      InspirationCategory(
        id: '4',
        name: 'Classic Nature',
        count: 104,
        hasViewMore: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '4-1',
            title: 'Natural Fresh',
            description: 'Light blue and pure white combination, like the morning sky',
            topBarColor: 0xFFB0C4DE,
            backgroundColor: 0xFFFFFFFF,
            accentColor: 0xFFFF0000,
            lineColors: [0xFF000000, 0xFF000000, 0xFF000000, 0xFF000000],
          ),
          InspirationPalette(
            id: '4-2',
            title: 'Gentle Pink Purple',
            description: 'Soft pink-purple tones, full of romance and tenderness',
            topBarColor: 0xFFFFB6C1,
            backgroundColor: 0xFFFFFFFF,
            accentColor: 0xFF8B008B,
            lineColors: [0xFF8B008B, 0xFF8B008B, 0xFF8B008B, 0xFF8B008B],
          ),
        ],
      ),
      InspirationCategory(
        id: '5',
        name: 'Palace Treasures',
        count: 287,
        hasViewMore: true,
        isLocked: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '5-1',
            title: 'Palace Red Wall',
            description: 'Classic vermilion and beige, showcasing Eastern classical aesthetics',
            topBarColor: 0xFF90A4AE,
            backgroundColor: 0xFFF5F5DC,
            accentColor: 0xFF8B0000,
            lineColors: [0xFF006400, 0xFF006400, 0xFF006400, 0xFF006400],
          ),
          InspirationPalette(
            id: '5-2',
            title: 'Green Bamboo',
            description: 'Fresh green tones, bringing vitality and energy',
            topBarColor: 0xFF006400,
            backgroundColor: 0xFF90EE90,
            accentColor: 0xFF90EE90,
            lineColors: [0xFF90EE90, 0xFF90EE90, 0xFF90EE90, 0xFF90EE90],
          ),
        ],
      ),
      InspirationCategory(
        id: '6',
        name: 'Superheroes',
        count: 17,
        hasViewMore: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '6-1',
            title: 'Heroic Spirit',
            description: 'Gold and red combination showing strength and courage, full of heroism',
            topBarColor: 0xFFFFD700,
            backgroundColor: 0xFF8B0000,
            accentColor: 0xFFFF0000,
            lineColors: [0xFFFF0000, 0xFFFF0000, 0xFFFF0000, 0xFFFF0000],
          ),
          InspirationPalette(
            id: '6-2',
            title: 'Deep Sea Blue',
            description: 'Contrast between deep blue and pure white, as deep as the ocean',
            topBarColor: 0xFFFF0000,
            backgroundColor: 0xFF000080,
            accentColor: 0xFF0000FF,
            lineColors: [0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF],
          ),
        ],
      ),
      InspirationCategory(
        id: '7',
        name: 'Early Access',
        count: 124,
        hasViewMore: true,
        isLocked: true,
        viewMoreText: 'Share to Unlock',
        palettes: [
          InspirationPalette(
            id: '7-1',
            title: 'Earth Tones',
            description: 'Warm earth tones, as stable and reliable as the earth',
            topBarColor: 0xFF8B7355,
            backgroundColor: 0xFFE0E0E0,
            accentColor: 0xFF000000,
            lineColors: [0xFFFF0000, 0xFFFF0000, 0xFFFF0000, 0xFFFF0000],
          ),
          InspirationPalette(
            id: '7-2',
            title: 'Midnight Blue',
            description: 'Gradient from deep blue to light blue, as mysterious as the night sky',
            topBarColor: 0xFF000080,
            backgroundColor: 0xFF000080,
            accentColor: 0xFF87CEEB,
            lineColors: [0xFFD2B48C, 0xFFD2B48C, 0xFFD2B48C, 0xFFD2B48C],
          ),
        ],
      ),
      InspirationCategory(
        id: '8',
        name: 'Pokemon',
        count: 109,
        hasViewMore: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '8-1',
            title: 'Energetic',
            description: 'Red and yellow combination full of energy, suitable for youthful designs',
            topBarColor: 0xFFFF0000,
            backgroundColor: 0xFFFFFF00,
            accentColor: 0xFF000000,
            lineColors: [0xFF000000, 0xFF000000, 0xFF000000, 0xFF000000],
          ),
          InspirationPalette(
            id: '8-2',
            title: 'Sunshine Orange',
            description: 'Warm orange tones, as warm as sunshine',
            topBarColor: 0xFFFFA500,
            backgroundColor: 0xFFFFA500,
            accentColor: 0xFFFFA500,
            lineColors: [0xFFFFA500, 0xFFFFA500, 0xFFFFA500, 0xFFFFA500],
          ),
        ],
      ),
      InspirationCategory(
        id: '9',
        name: 'Community Sharing',
        count: 27,
        hasViewMore: true,
        viewMoreText: 'View More',
        palettes: [
          InspirationPalette(
            id: '9-1',
            title: 'Elegant Beige',
            description: 'Soft beige tones, elegant and comfortable',
            topBarColor: 0xFFF5F5DC,
            backgroundColor: 0xFFF5F5DC,
            accentColor: 0xFF808080,
            lineColors: [0xFF8B4513, 0xFF8B4513, 0xFF8B4513, 0xFF8B4513],
          ),
          InspirationPalette(
            id: '9-2',
            title: 'Gray Balance',
            description: 'Balance between gray and orange, very modern',
            topBarColor: 0xFFD3D3D3,
            backgroundColor: 0xFFE0E0E0,
            accentColor: 0xFFFFA500,
            lineColors: [0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB, 0xFF87CEEB],
          ),
        ],
      ),
    ];
  }

  @override
  void onClose() {
    super.onClose();
  }
}

