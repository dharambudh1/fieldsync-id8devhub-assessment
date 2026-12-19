import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/core/security/agent_pin_verifier.dart';

void main() {
  group('AgentPinVerifier', () {
    test('accepts matching salted SHA-256 PINs for each agent', () {
      expect(AgentPinVerifier.verify(agentId: 'agent_1', pin: '1111'), isTrue);
      expect(AgentPinVerifier.verify(agentId: 'agent_2', pin: '2222'), isTrue);
      expect(AgentPinVerifier.verify(agentId: 'agent_3', pin: '3333'), isTrue);
    });

    test('rejects incorrect or cross-agent PINs', () {
      expect(AgentPinVerifier.verify(agentId: 'agent_1', pin: '0000'), isFalse);
      expect(AgentPinVerifier.verify(agentId: 'agent_1', pin: '2222'), isFalse);
      expect(AgentPinVerifier.verify(agentId: 'agent_2', pin: '1111'), isFalse);
      expect(AgentPinVerifier.verify(agentId: 'unknown', pin: '1111'), isFalse);
    });

    test('exposes reviewer demo hints', () {
      expect(AgentPinVerifier.demoHintFor('agent_1'), '1111');
      expect(AgentPinVerifier.demoHintFor('agent_2'), '2222');
      expect(AgentPinVerifier.demoHintFor('agent_3'), '3333');
    });
  });
}
