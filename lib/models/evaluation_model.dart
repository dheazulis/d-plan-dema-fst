class EvaluationModel {
  final String id;
  final String programId;
  final String programName;
  final String department;
  final String note;
  final String recommendation;
  final String evaluatorUsername;
  final DateTime createdAt;

  EvaluationModel({
    required this.id,
    required this.programId,
    required this.programName,
    required this.department,
    required this.note,
    required this.recommendation,
    required this.evaluatorUsername,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'programId': programId,
      'programName': programName,
      'department': department,
      'note': note,
      'recommendation': recommendation,
      'evaluatorUsername': evaluatorUsername,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory EvaluationModel.fromMap(Map<String, dynamic> map) {
    return EvaluationModel(
      id: map['id'] as String,
      programId: map['programId'] as String,
      programName: map['programName'] as String,
      department: map['department'] as String,
      note: map['note'] as String,
      recommendation: map['recommendation'] as String,
      evaluatorUsername: map['evaluatorUsername'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
