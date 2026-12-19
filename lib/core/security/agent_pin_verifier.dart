import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Verifies per-agent offline login PINs using salted SHA-256 hashes.
///
/// NOTE: Preset demo PIN hints are exposed strictly for reviewer convenience
/// in this take-home assessment. Production deployments should replace this
/// with server-backed authentication (e.g. Firebase Auth + `firestore.rules`).
class AgentPinVerifier {
  AgentPinVerifier._();

  static const Map<String, String> _saltedHashes = {
    'agent_1':
        'd8cf4e6594775e8ba9adeb1610cdc67f096067a72dba8426c1e3584697b130b4',
    'agent_2':
        'fa9e8a173ff0ae943c701d498cdb98acb52512207853dd9d4167da5af0b276ed',
    'agent_3':
        '17997fa816f00e7e96d86c1485bfaab78fad21c37f27db9ac737301a2b664bba',
  };

  /// Reviewer demo hints displayed subtly inside the unlock modal.
  static const Map<String, String> _demoHints = {
    'agent_1': '1111',
    'agent_2': '2222',
    'agent_3': '3333',
  };

  /// Returns the demo PIN hint for [agentId], or `null` if unknown.
  static String? demoHintFor(String agentId) => _demoHints[agentId];

  /// Returns `true` when [pin] matches the salted SHA-256 hash for [agentId].
  static bool verify({required String agentId, required String pin}) {
    final expected = _saltedHashes[agentId];
    if (expected == null) return false;
    final salt = 'fieldsync_${agentId}_v1';
    final actual = sha256
        .convert(utf8.encode('$salt:${pin.trim()}'))
        .toString();
    return actual == expected;
  }
}
