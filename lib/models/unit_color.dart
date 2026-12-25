/// Supported unit and carriage colors for color-matching sorting levels.
enum UnitColor {
  crimson,
  azure,
  emerald,
  amber,
  violet,
  teal;

  /// Parses a [UnitColor] from a case-insensitive JSON string.
  static UnitColor fromJson(String value) {
    final normalized = value.trim().toLowerCase();
    for (final color in UnitColor.values) {
      if (color.name == normalized) {
        return color;
      }
    }
    throw FormatException('Unknown UnitColor: "$value"');
  }

  /// Serializes this color to its canonical lowercase JSON string.
  String toJson() => name;
}
