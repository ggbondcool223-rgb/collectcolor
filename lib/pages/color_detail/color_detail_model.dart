enum ColorDetailSource {
  home,
  inspiration,
  album,
  favorites,
}

class ColorDetail {
  final String id;
  final String name;
  final List<ColorItem> colors;
  final ColorDetailSource? source;
  final String? sourceId;

  ColorDetail({
    required this.id,
    required this.name,
    required this.colors,
    this.source,
    this.sourceId,
  });
}

class ColorItem {
  final String id;
  final String name;
  final List<int> gradientColors;
  final int mainColor;

  ColorItem({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.mainColor,
  });
}

