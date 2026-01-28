import '../home/home_model.dart';

class AlbumPalette {
  final String id;
  final String name;
  final String? imagePath;
  final List<int>? gradientColors;
  final List<PaletteColor> swatches;
  final int? count;
  final bool isLocked;
  final String? subtitle;

  AlbumPalette({
    required this.id,
    required this.name,
    this.imagePath,
    this.gradientColors,
    required this.swatches,
    this.count,
    this.isLocked = false,
    this.subtitle,
  });
}

