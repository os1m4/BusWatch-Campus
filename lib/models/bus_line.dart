class BusLine {
  final int id;
  final String code;
  final String name;
  final String colorHex;

  const BusLine({
    required this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  factory BusLine.fromMap(Map<String, dynamic> m) => BusLine(
        id: m['id'] as int,
        code: m['code'] as String,
        name: m['name'] as String,
        colorHex: m['color_hex'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'code': code,
        'name': name,
        'color_hex': colorHex,
      };

  ColorValue get colorValue {
    final hex = colorHex.replaceFirst('#', '');
    return int.parse('FF$hex', radix: 16);
  }
}

typedef ColorValue = int;
