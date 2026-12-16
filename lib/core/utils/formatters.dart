class Formatters {
  Formatters._();

  /// 2500 -> "₹2,500"; 99.5 -> "₹99.50". Null -> empty string.
  static String price(double? value) {
    if (value == null) return '';
    final isWhole = value == value.roundToDouble();
    final fixed = value.toStringAsFixed(isWhole ? 0 : 2);
    final parts = fixed.split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]},',
    );
    return '₹$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  /// Plain text from the HTML some descriptions use ("<p>Hi</p>" -> "Hi").
  static String stripHtml(String? html) {
    if (html == null) return '';
    return html
        .replaceAll(
          RegExp(r'</(p|li|ol|ul|div)>|<br\s*/?>', caseSensitive: false),
          '\n',
        )
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')
        .trim();
  }

  /// "20:00" -> "08:00 PM". Unparseable input is returned unchanged.
  static String time12(String hhmm) {
    final parts = hhmm.split(':');
    final h = parts.length == 2 ? int.tryParse(parts[0]) : null;
    if (h == null || h < 0 || h > 23) return hhmm;
    final hour = h % 12 == 0 ? 12 : h % 12;
    return '${hour.toString().padLeft(2, '0')}:${parts[1]} ${h < 12 ? 'AM' : 'PM'}';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// 2026-12-15 -> "15 Dec 2026"; null -> empty string.
  static String date(DateTime? d) =>
      d == null ? '' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// "out_for_delivery" / "PENDING" -> "Out for delivery" / "Pending".
  static String statusLabel(String status) {
    final words = status.replaceAll(RegExp(r'[_\-\s]+'), ' ').trim();
    if (words.isEmpty) return '';
    return words[0].toUpperCase() + words.substring(1).toLowerCase();
  }

  /// 16 -> "-16%"; null -> empty string.
  static String discount(int? percent) => percent == null ? '' : '-$percent%';

  /// 5.85 -> "5.9 km"; null -> empty string.
  static String distanceKm(double? km) =>
      km == null ? '' : '${km.toStringAsFixed(1)} km';
}
