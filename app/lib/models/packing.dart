import '../core/utils/json_read.dart';

class Packing {
  final int grams;
  const Packing(this.grams);
  static Packing? parse(String name, Map<String, dynamic> json) {
    final unit = readString(json['weight_unit']).toLowerCase();
    final value = readString(json['weight']);
    final text = unit.isNotEmpty && value.isNotEmpty
        ? '$value $unit'
        : name.toLowerCase();
    if (RegExp(r'\d\s*(?:кг|г|гр)\s*[xх×*]\s*\d').hasMatch(name.toLowerCase()))
      return null;
    if (RegExp(r'\d\s*[-–×хx*]\s*\d|~|≈|весов|за кг|/кг|от \d').hasMatch(text))
      return null;
    final matches = RegExp(
      r'(?:^|[\s(])(\d+(?:[.,]\d+)?)\s*(кг|kg|грамм|гр|г|g)(?:$|[\s).,;])',
    ).allMatches(text).toList();
    if (matches.length != 1) return null;
    final match = matches.single;
    final number = double.tryParse(match[1]!.replaceAll(',', '.'));
    if (number == null || !number.isFinite || number <= 0) return null;
    final grams = (number * (['кг', 'kg'].contains(match[2]) ? 1000 : 1))
        .round();
    return grams > 0 ? Packing(grams) : null;
  }

  int packs(int targetGrams) => (targetGrams + grams - 1) ~/ grams;
  String weight(int count) => grams * count >= 1000
      ? '${(count * grams / 1000).toString().replaceAll('.', ',')} кг'
      : '${grams * count} г';
}
