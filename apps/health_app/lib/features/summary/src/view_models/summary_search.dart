/// Search aliases copied from the HTML prototype. This is a presentation search
/// aid, never a medical identity mapping or a rule for merging source results.
abstract final class SummarySearch {
  static const aliases = {
    'лпнп': 'ldl',
    'ldl': 'лпнп',
    'лпвп': 'hdl',
    'hdl': 'лпвп',
    'сахар': 'глюкоза',
    'hba1c': 'гликированный',
    'гликир': 'hba1c',
    'tsh': 'ттг',
    'ттг': 'tsh',
    'alt': 'алат',
    'ast': 'асат',
    'crp': 'срб',
    'железо': 'ферритин',
    'витамин д': '25(oh)',
    'vitamin d': '25(oh)',
    'гемоглобин': 'гемоглобин',
    'b12': 'b12',
  };

  static String normalize(String text) =>
      text.toLowerCase().replaceAll('ё', 'е');
  static List<String> terms(String query) {
    final normalized = normalize(query.trim());
    if (normalized.isEmpty) return const [];
    return {
      normalized,
      for (final e in aliases.entries)
        if (normalized.contains(e.key)) e.value,
    }.toList(growable: false);
  }

  static bool matches(String text, String query) =>
      query.trim().isEmpty || terms(query).any(normalize(text).contains);

  /// Substring ranges in source text: text is displayed unchanged.
  static List<(int, int)> highlights(String text, String query) {
    final normalized = normalize(text), hits = <(int, int)>[];
    // Normalization only changes casing/ё, so source indices remain valid.
    for (final term in terms(query)) {
      var start = 0;
      while (start < normalized.length) {
        final at = normalized.indexOf(term, start);
        if (at < 0) break;
        hits.add((at, at + term.length));
        start = at + term.length;
      }
    }
    hits.sort((a, b) => a.$1.compareTo(b.$1));
    final merged = <(int, int)>[];
    for (final hit in hits) {
      if (merged.isNotEmpty && hit.$1 <= merged.last.$2) {
        final previous = merged.removeLast();
        merged.add((previous.$1, hit.$2 > previous.$2 ? hit.$2 : previous.$2));
      } else {
        merged.add(hit);
      }
    }
    return merged;
  }
}
