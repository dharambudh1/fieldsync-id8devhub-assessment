import '../../domain/entities/agent.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'FieldSync';
  static const String appTagline = 'Offline-first field visit logging';

  // Firestore structure
  static const String agentsCollection = 'agents';
  static const String visitsCollection = 'visits';
  static const String storagePhotosPrefix = 'visit_photos';

  // Local persistence keys (never wiped on logout!)
  static const String activeAgentIdKey = 'active_agent_id';
  static const String themeModeKey = 'app_theme_mode';
  static const String networkModeKey = 'network_simulator_mode';
  static const String outboxPrefix = 'visits_outbox_';

  // Preset field agents for quick switching
  static const List<Agent> presetAgents = [
    Agent(
      id: 'agent_1',
      name: 'Agent 1',
      role: 'North Zone Field Rep',
      territory: 'Sector A · Downtown',
      initials: 'A1',
    ),
    Agent(
      id: 'agent_2',
      name: 'Agent 2',
      role: 'Central Zone Field Rep',
      territory: 'Sector B · Market Hub',
      initials: 'A2',
    ),
    Agent(
      id: 'agent_3',
      name: 'Agent 3',
      role: 'South Zone Field Rep',
      territory: 'Sector C · Industrial Park',
      initials: 'A3',
    ),
  ];

  // Retry defaults
  static const int maxRetryAttempts = 5;
  static const Duration baseRetryDelay = Duration(seconds: 1);
  static const Duration maxRetryDelay = Duration(seconds: 30);
}
