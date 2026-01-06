class Inspection {
  final int? id;
  final int roomId;
  final DateTime date;
  final String conditionNotes;
  final String? photoUrl;
  final String? inspectorName;
  final DateTime createdAt;
  final DateTime updatedAt;

  Inspection({
    this.id,
    required this.roomId,
    required this.date,
    required this.conditionNotes,
    this.photoUrl,
    this.inspectorName,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'room_id': roomId,
      'date': date.toIso8601String(),
      'condition_notes': conditionNotes,
      'photo_url': photoUrl,
      'inspector_name': inspectorName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Inspection.fromMap(Map<String, dynamic> map) {
    return Inspection(
      id: map['id'] as int?,
      roomId: map['room_id'] as int,
      date: DateTime.parse(map['date'] as String),
      conditionNotes: map['condition_notes'] as String,
      photoUrl: map['photo_url'] as String?,
      inspectorName: map['inspector_name'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Inspection copyWith({
    int? id,
    int? roomId,
    DateTime? date,
    String? conditionNotes,
    String? photoUrl,
    String? inspectorName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Inspection(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      date: date ?? this.date,
      conditionNotes: conditionNotes ?? this.conditionNotes,
      photoUrl: photoUrl ?? this.photoUrl,
      inspectorName: inspectorName ?? this.inspectorName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
