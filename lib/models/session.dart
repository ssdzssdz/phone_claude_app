class SessionInfo {
  final String id;
  final String name;
  final String workDir;
  final String status;
  final int lastActive;

  const SessionInfo({
    required this.id,
    required this.name,
    required this.workDir,
    required this.status,
    required this.lastActive,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      workDir: json['work_dir'] as String? ?? '',
      status: json['status'] as String? ?? 'running',
      lastActive: json['last_active'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'work_dir': workDir,
        'status': status,
        'last_active': lastActive,
      };
}
