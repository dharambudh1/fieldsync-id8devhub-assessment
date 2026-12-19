import '../../core/utils/date_utils.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';

/// Pure filtering and sorting helper for the Today's Visits schedule list.
class VisitsQueryHelper {
  VisitsQueryHelper._();

  static List<Visit> filter({
    required List<Visit> all,
    required DateTime selectedDate,
    required String query,
    required VisitOutcome? outcomeFilter,
  }) {
    final normalized = query.trim().toLowerCase();
    return all.where((v) {
      if (!AppDateUtils.isSameDay(v.visitDate, selectedDate)) return false;
      if (outcomeFilter != null && v.outcome != outcomeFilter) return false;
      if (normalized.isEmpty) return true;
      return v.shopName.toLowerCase().contains(normalized) ||
          v.note.toLowerCase().contains(normalized);
    }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
}
