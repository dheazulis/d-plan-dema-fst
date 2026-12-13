class ProgramModel {
  final String id;
  final String name;
  final String description;
  final String department;
  final String responsible;
  final String target;
  final DateTime deadline;
  final String status;
  final String obstacle;
  final DateTime createdAt;

  ProgramModel({
    required this.id,
    required this.name,
    required this.description,
    required this.department,
    required this.responsible,
    required this.target,
    required this.deadline,
    this.status = 'Belum Dimulai',
    this.obstacle = '',
    required this.createdAt,
  });

  // Mengubah data menjadi Map untuk disimpan ke Sembast.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'department': department,
      'responsible': responsible,
      'target': target,
      'deadline': deadline.toIso8601String(),
      'status': status,
      'obstacle': obstacle,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Mengambil data dari Map dan mengubahnya menjadi objek.
  factory ProgramModel.fromMap(Map<String, dynamic> map) {
    return ProgramModel(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      department: map['department'] as String,
      responsible: map['responsible'] as String,
      target: map['target'] as String,
      deadline: DateTime.parse(map['deadline'] as String),
      status: map['status'] as String? ?? 'Belum Dimulai',
      obstacle: map['obstacle'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  // Membuat salinan data dengan perubahan tertentu.
  ProgramModel copyWith({
    String? name,
    String? description,
    String? responsible,
    String? target,
    DateTime? deadline,
    String? status,
    String? obstacle,
  }) {
    return ProgramModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      department: department,
      responsible: responsible ?? this.responsible,
      target: target ?? this.target,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      obstacle: obstacle ?? this.obstacle,
      createdAt: createdAt,
    );
  }
}
