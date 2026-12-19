class Agent {
  const Agent({
    required this.id,
    required this.name,
    required this.role,
    required this.territory,
    required this.initials,
  });

  final String id;
  final String name;
  final String role;
  final String territory;
  final String initials;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Agent && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
