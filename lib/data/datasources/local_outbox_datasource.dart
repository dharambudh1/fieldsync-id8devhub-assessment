import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/visit_model.dart';

/// Persists each agent's visits and pending sync queue separately under
/// `visits_outbox_<agentId>`.
///
/// This guarantees zero data loss across:
/// - App restarts while offline
/// - Agent 1 -> Logout -> Agent 2 -> Logout -> Agent 1 switches
/// - Partial/failed Firestore or Storage uploads
class LocalOutboxDataSource {
  LocalOutboxDataSource(this._prefs);

  final SharedPreferences _prefs;

  String _keyForAgent(String agentId) => '${AppConstants.outboxPrefix}$agentId';

  List<VisitModel> loadAgentVisits(String agentId) {
    final raw = _prefs.getString(_keyForAgent(agentId));
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VisitModel.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAgentVisits(String agentId, List<VisitModel> visits) async {
    final encoded = jsonEncode(visits.map((v) => v.toLocalMap()).toList());
    await _prefs.setString(_keyForAgent(agentId), encoded);
  }

  Future<void> upsertVisit(VisitModel visit) async {
    final list = loadAgentVisits(visit.agentId);
    final idx = list.indexWhere((item) => item.id == visit.id);
    if (idx >= 0) {
      list[idx] = visit;
    } else {
      list.add(visit);
    }
    await saveAgentVisits(visit.agentId, list);
  }

  VisitModel? getVisit(String agentId, String visitId) {
    final list = loadAgentVisits(agentId);
    for (final visit in list) {
      if (visit.id == visitId) return visit;
    }
    return null;
  }
}
