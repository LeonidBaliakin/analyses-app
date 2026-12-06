import 'health_records.dart';

enum ReferencePosition { below, within, above }

/// Recognizes intervals that are fully expressed as numeric bounds in the
/// original text. Comparisons, prose, multiple intervals and qualifiers keep
/// their source representation without producing a range classification.
final class LabReferenceRange {
  const LabReferenceRange._(this.lower, this.upper, this.isExclusive);

  static const _number = r'[+-]?\d+(?:[.,]\d+)?';
  static final _interval = RegExp('^($_number)\\s*[-–—]\\s*($_number)\$');
  static final _limit = RegExp('^([<>]=?|[≤≥])\\s*($_number)\$');
  static final _numeric = RegExp('^$_number\$');

  final String? lower, upper;
  final bool isExclusive;

  static LabReferenceRange? parse(String text) {
    if (_interval.firstMatch(text.trim()) case final interval?) {
      final lower = interval.group(1)!, upper = interval.group(2)!;
      if (_compare(lower, upper) > 0) return null;
      return LabReferenceRange._(lower, upper, false);
    }
    final limit = _limit.firstMatch(text.trim());
    if (limit == null) return null;
    final operator = limit.group(1)!, bound = limit.group(2)!;
    final lower = operator.startsWith('>') || operator == '≥';
    return LabReferenceRange._(
      lower ? bound : null,
      lower ? null : bound,
      operator == '>' || operator == '<',
    );
  }

  ReferencePosition? positionOf(SourceValue value) {
    final text = value.raw.trim();
    if (value.kind != ResultValueKind.numeric || !_numeric.hasMatch(text)) {
      return null;
    }
    if (lower case final bound?) {
      final order = _compare(text, bound);
      if (order < 0 || order == 0 && isExclusive) {
        return ReferencePosition.below;
      }
    }
    if (upper case final bound?) {
      final order = _compare(text, bound);
      if (order > 0 || order == 0 && isExclusive) {
        return ReferencePosition.above;
      }
    }
    return ReferencePosition.within;
  }

  static int _compare(String a, String b) {
    (BigInt, int) decimal(String text) {
      final pieces = text.split(RegExp(r'[.,]'));
      final scale = pieces.length == 1 ? 0 : pieces[1].length;
      return (BigInt.parse(pieces.join()), scale);
    }

    final (x, sx) = decimal(a);
    final (y, sy) = decimal(b);
    if (sx == sy) return x.compareTo(y);
    final ten = BigInt.from(10);
    return sx < sy
        ? (x * ten.pow(sy - sx)).compareTo(y)
        : x.compareTo(y * ten.pow(sx - sy));
  }
}
