class ProgramModel {
  final String id;
  final String name;
  final String description;
  final String department;
  final String responsible;
  final String target;
  final String activityTime;
  final String audience;
  final DateTime deadline;
  final String status;
  final String obstacle;
  final int progress;
  final DateTime createdAt;
  final String evaluationNote;
  final String improvementRecommendation;

  ProgramModel({
    required this.id,
    required this.name,
    required this.description,
    required this.department,
    required this.responsible,
    required this.target,
    this.activityTime = '',
    this.audience = '',
    required this.deadline,
    this.status = 'Belum Dimulai',
    this.obstacle = '',
    this.progress = 0,
    required this.createdAt,
    this.evaluationNote = '',
    this.improvementRecommendation = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'department': department,
      'responsible': responsible,
      'target': target,
      'activityTime': activityTime,
      'audience': audience,
      'deadline': deadline.toIso8601String(),
      'status': status,
      'obstacle': obstacle,
      'progress': progress,
      'createdAt': createdAt.toIso8601String(),
      'evaluationNote': evaluationNote,
      'improvementRecommendation': improvementRecommendation,
    };
  }

  factory ProgramModel.fromMap(Map<String, dynamic> map) {
    return ProgramModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      department: map['department'] as String,
      responsible: map['responsible'] as String,
      target: map['target'] as String,
      activityTime: map['activityTime'] as String? ?? '',
      audience: map['audience'] as String? ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      status: map['status'] as String? ?? 'Belum Dimulai',
      obstacle: map['obstacle'] as String? ?? '',
      progress: (map['progress'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
      evaluationNote: map['evaluationNote'] as String? ?? '',
      improvementRecommendation:
          map['improvementRecommendation'] as String? ?? '',
    );
  }

  ProgramModel copyWith({
    String? name,
    String? description,
    String? responsible,
    String? target,
    String? activityTime,
    String? audience,
    DateTime? deadline,
    String? status,
    String? obstacle,
    int? progress,
    String? evaluationNote,
    String? improvementRecommendation,
  }) {
    return ProgramModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      department: department,
      responsible: responsible ?? this.responsible,
      target: target ?? this.target,
      activityTime: activityTime ?? this.activityTime,
      audience: audience ?? this.audience,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      obstacle: obstacle ?? this.obstacle,
      progress: progress ?? this.progress,
      createdAt: createdAt,
      evaluationNote: evaluationNote ?? this.evaluationNote,
      improvementRecommendation:
          improvementRecommendation ?? this.improvementRecommendation,
    );
  }
}
