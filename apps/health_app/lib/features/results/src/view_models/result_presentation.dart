import '../../../../presentation/demo_catalog.dart';

/// Calculations are limited to the explicitly synthetic source fixture. Actual
/// medical comparison uses the domain's compatibility rules upstream.
String? demoResultDelta(DemoPoint? current, DemoPoint? previous) {
  if (current == null || previous == null || current.date == previous.date) {
    return null;
  }
  final number = RegExp(r'^[+-]?\d+(?:[.,]\d+)?$');
  if (!number.hasMatch(current.raw.trim()) ||
      !number.hasMatch(previous.raw.trim())) {
    return null;
  }
  final a = current.raw.trim().replaceAll(',', '.'),
      b = previous.raw.trim().replaceAll(',', '.');
  final precision = [a, b]
      .map((s) => s.contains('.') ? s.split('.').last.length : 0)
      .reduce((a, b) => a > b ? a : b);
  BigInt scaled(String value) {
    final negative = value.startsWith('-');
    final unsigned = value.replaceFirst(RegExp('^[+-]'), '');
    final parts = unsigned.split('.');
    final digits =
        parts.first +
        (parts.length == 1 ? '' : parts.last).padRight(precision, '0');
    return BigInt.parse(digits) * (negative ? -BigInt.one : BigInt.one);
  }

  final delta = scaled(a) - scaled(b);
  if (delta == BigInt.zero) {
    return '=';
  }
  var digits = delta.abs().toString().padLeft(precision + 1, '0');
  if (precision > 0) {
    digits =
        '${digits.substring(0, digits.length - precision)}.${digits.substring(digits.length - precision)}'
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
  }
  final separator = current.raw.contains(',') ? ',' : '.';
  return '${delta.isNegative ? '−' : '+'}${digits.replaceAll('.', separator)}';
}

final class DemoReferenceScale {
  DemoReferenceScale(DemoResult result) {
    final point = result.current, low = result.low, high = result.high;
    if (point == null ||
        (low == null && high == null) ||
        !point.value.isFinite ||
        !RegExp(r'^[+-]?\d+(?:[.,]\d+)?$').hasMatch(point.raw.trim())) {
      return;
    }
    final value = point.value;
    double a, b;
    if (low != null && high != null) {
      final padding = (high - low) * .25;
      a = low - padding;
      b = high + padding;
    } else if (low != null) {
      final span = [
        low.abs(),
        (value - low).abs(),
        1.0,
      ].reduce((a, b) => a > b ? a : b);
      a = low - span * .3;
      b = (value > low ? value : low) + span * .3;
    } else {
      final bound = high!,
          span = [
            bound.abs(),
            (value - bound).abs(),
            1.0,
          ].reduce((a, b) => a > b ? a : b);
      a = (value < bound ? value : bound) - span * .3;
      b = bound + span * .3;
    }
    final extra = (high != null && low != null)
        ? (high - low) * .1
        : (value.abs() * .1 > .1 ? value.abs() * .1 : .1);
    if (value < a) {
      a = value - extra;
    }
    if (value > b) {
      b = value + extra;
    }
    if (a < 0 && (low == null || low >= 0)) {
      a = 0;
    }
    if (b <= a) {
      return;
    }
    fraction = ((value - a) / (b - a)).clamp(0, 1);
    lower = low == null ? 0 : ((low - a) / (b - a)).clamp(0, 1);
    upper = high == null ? 1 : ((high - a) / (b - a)).clamp(0, 1);
    valid = true;
  }
  bool valid = false;
  double fraction = .5, lower = 0, upper = 1;
}

const _specialties = [
  ['терапевт', 'эндокринолог'],
  ['терапевт', 'гематолог'],
  ['терапевт', 'кардиолог', 'эндокринолог'],
  ['терапевт', 'эндокринолог', 'гастроэнтеролог'],
  ['терапевт', 'гематолог', 'гинеколог'],
  ['терапевт', 'нефролог', 'кардиолог'],
  ['аллерголог-иммунолог'],
  ['эндокринолог', 'уролог', 'гинеколог'],
  ['терапевт', 'гастроэнтеролог', 'инфекционист'],
  ['терапевт', 'нефролог', 'ревматолог', 'уролог'],
  ['гастроэнтеролог', 'инфекционист'],
  ['онколог', 'терапевт'],
  ['гематолог', 'терапевт'],
  ['терапевт', 'ревматолог'],
  ['инфекционист', 'терапевт'],
  ['терапевт', 'нефролог', 'уролог'],
];
const _indicatorSpecialties = {
  '7-0': ['эндокринолог', 'уролог'],
  '7-1': ['эндокринолог'],
  '7-2': ['эндокринолог'],
  '9-0': ['терапевт', 'ревматолог', 'нефролог'],
};

/// Source reference association for discovery only, never a doctor's verified
/// qualification or a prescribed test. IDs refer to DemoCatalog rows.
List<String> demoResultSpecialties(DemoCatalog catalog, String resultId) {
  final result = catalog.results.where((r) => r.id == resultId).firstOrNull;
  if (result == null) {
    return const [];
  }
  return List.unmodifiable(
    _indicatorSpecialties[resultId] ?? demoSystemSpecialties(result.systemId),
  );
}

List<String> demoSystemSpecialties(int systemId) =>
    systemId >= 0 && systemId < _specialties.length
    ? List.unmodifiable(_specialties[systemId])
    : const [];
