import 'package:medical_domain/medical_domain.dart';

enum AccessStatus { open, expired, closed, requested }

/// Synthetic presentation entries from HTML DOCS/SH. Not server permissions.
final class DemoAccessEntry {
  const DemoAccessEntry({
    required this.id,
    required this.name,
    required this.status,
    required this.opened,
    this.incoming = false,
    this.permanent = true,
    this.relation = '',
    this.lastViewed = '',
    this.lastAnalysis = '',
    this.closed,
  });
  final String id, name, relation, lastViewed, lastAnalysis;
  final AccessStatus status;
  final CalendarDate opened;
  final CalendarDate? closed;
  final bool incoming, permanent;
  DemoAccessEntry withStatus(AccessStatus value, CalendarDate today) =>
      DemoAccessEntry(
        id: id,
        name: name,
        status: value,
        opened: opened,
        incoming: incoming,
        permanent: permanent,
        relation: relation,
        lastViewed: lastViewed,
        lastAnalysis: lastAnalysis,
        closed: value == AccessStatus.closed
            ? today
            : value == AccessStatus.open
            ? null
            : closed,
      );
}

final class ReadOnlyProfileInfo {
  const ReadOnlyProfileInfo({
    required this.name,
    this.birthDate = '',
    this.height = '',
    this.city = '',
  });
  final String name, birthDate, height, city;
}
