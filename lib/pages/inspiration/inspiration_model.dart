class InspirationCategory {
  final String id;
  final String name;
  final int count;
  final List<InspirationPalette> palettes;
  final bool hasViewMore;
  final bool isLocked;
  final String? viewMoreText;

  InspirationCategory({
    required this.id,
    required this.name,
    required this.count,
    required this.palettes,
    this.hasViewMore = false,
    this.isLocked = false,
    this.viewMoreText,
  });
}

class InspirationPalette {
  final String id;
  final String title;
  final String description;
  final int topBarColor;
  final int backgroundColor;
  final int accentColor;
  final List<int> lineColors;

  InspirationPalette({
    required this.id,
    required this.title,
    required this.description,
    required this.topBarColor,
    required this.backgroundColor,
    required this.accentColor,
    required this.lineColors,
  });
}

