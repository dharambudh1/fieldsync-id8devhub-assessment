import 'dart:async';

import '../../domain/entities/visit.dart';
import '../datasources/local_outbox_datasource.dart';

/// Manages per-agent broadcast streams backed by [LocalOutboxDataSource].
class VisitStreamHub {
  VisitStreamHub(this._outbox);

  final LocalOutboxDataSource _outbox;
  final Map<String, StreamController<List<Visit>>> _controllers = {};

  List<Visit> visibleVisits(String agentId) =>
      _outbox.loadAgentVisits(agentId).where((v) => !v.isDeleted).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Stream<List<Visit>> watch(String agentId) {
    // ignore: close_sinks - stored in `_controllers` and closed in `dispose()`.
    final controller = _controllers.putIfAbsent(
      agentId,
      StreamController<List<Visit>>.broadcast,
    );
    return Stream<List<Visit>>.multi((multi) {
      multi.add(visibleVisits(agentId));
      final sub = controller.stream.listen(multi.add, onError: multi.addError);
      multi.onCancel = sub.cancel;
    });
  }

  void emit(String agentId) {
    // ignore: close_sinks - owned by `_controllers` and closed in `dispose()`.
    final controller = _controllers[agentId];
    if (controller != null && !controller.isClosed) {
      controller.add(visibleVisits(agentId));
    }
  }

  void dispose() {
    for (final c in _controllers.values) {
      unawaited(c.close());
    }
    _controllers.clear();
  }
}
