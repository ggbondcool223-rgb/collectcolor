class ColorPalette {
  final String id;
  final String name;
  final List<int> gradientColors;
  final List<PaletteColor> swatches;

  ColorPalette({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.swatches,
  });
}

class PaletteColor {
  final int color;

  PaletteColor({required this.color});
}

