enum TargetType { teacher, event }

class Target {
  const Target({
    required this.id,
    required this.name,
    required this.type,
    required this.subtitle,
  });

  final String id;
  final String name;
  final TargetType type;
  final String subtitle;

  String get typeLabel => type == TargetType.teacher ? 'Teacher' : 'Event';

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'subtitle': subtitle,
    };
  }

  factory Target.fromMap(String id, Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'teacher';
    return Target(
      id: id,
      name: map['name'] as String? ?? '',
      type: typeName == 'event' ? TargetType.event : TargetType.teacher,
      subtitle: map['subtitle'] as String? ?? '',
    );
  }
}