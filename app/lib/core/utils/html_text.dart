// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

String decodeHtmlEntities(String value) {
  var result = value;

  result = result.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);?'), (match) {
    final code = int.tryParse(match.group(1) ?? '', radix: 16);
    return _safeCodePoint(code, match.group(0) ?? '');
  });
  result = result.replaceAllMapped(RegExp(r'&#([0-9]+);?'), (match) {
    final code = int.tryParse(match.group(1) ?? '');
    return _safeCodePoint(code, match.group(0) ?? '');
  });

  const entities = <String, String>{
    '&nbsp;': ' ',
    '&amp;': '&',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&ndash;': '–',
    '&mdash;': '—',
    '&hellip;': '…',
    '&laquo;': '«',
    '&raquo;': '»',
    '&times;': '×',
    '&reg;': '®',
    '&trade;': '™',
  };
  for (final entry in entities.entries) {
    result = result.replaceAll(entry.key, entry.value);
  }
  return result;
}

String stripHtmlText(String value) => decodeHtmlEntities(value)
    .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]*>'), ' ')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')
    .trim();

String normalizeCurrencySymbol(String value) {
  final decoded = decodeHtmlEntities(value).trim();
  if (value.contains('&#') ||
      decoded.isEmpty ||
      decoded == 'RUB' ||
      decoded == 'руб.') {
    return '₽';
  }
  final runes = decoded.runes.toList(growable: false);
  if (runes.length > 3 || runes.any((code) => code < 32 || code > 0x20BF)) {
    return '₽';
  }
  return decoded;
}

String _safeCodePoint(int? code, String fallback) {
  if (code == null || code <= 0 || code > 0x10FFFF) return fallback;
  try {
    return String.fromCharCode(code);
  } on RangeError {
    return fallback;
  }
}
