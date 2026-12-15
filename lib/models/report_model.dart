class ReportModel {
  final String id;
  final String programId;
  final String programName;
  final String department;
  final String progressReport;
  final String obstacle;
  final String senderUsername;
  final DateTime submittedAt;

  ReportModel({
    required this.id,
    required this.programId,
    required this.programName,
    required this.department,
    required this.progressReport,
    required this.obstacle,
    this.senderUsername = '',
    required this.submittedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'programId': programId,
      'programName': programName,
      'department': department,
      'progressReport': progressReport,
      'obstacle': obstacle,
      'senderUsername': senderUsername,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] as String,
      programId: map['programId'] as String,
      programName: map['programName'] as String,
      department: map['department'] as String,
      progressReport: map['progressReport'] as String? ?? '',
      obstacle: map['obstacle'] as String? ?? '',
      senderUsername: map['senderUsername'] as String? ?? '',
      submittedAt: DateTime.parse(
        map['submittedAt'] as String,
      ),
    );
  }
}
