class Room {
  final int? id;
  final String number;
  final String type;
  final double price;
  final String status;
  final String? facilities;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Room({
    this.id,
    required this.number,
    required this.type,
    required this.price,
    required this.status,
    this.facilities,
    this.photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'type': type,
      'price': price,
      'status': status,
      'facilities': facilities,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] as int?,
      number: map['number'] as String,
      type: map['type'] as String,
      price: (map['price'] as num).toDouble(),
      status: map['status'] as String,
      facilities: map['facilities'] as String?,
      photoUrl: map['photo_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Room copyWith({
    int? id,
    String? number,
    String? type,
    double? price,
    String? status,
    String? facilities,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Room(
      id: id ?? this.id,
      number: number ?? this.number,
      type: type ?? this.type,
      price: price ?? this.price,
      status: status ?? this.status,
      facilities: facilities ?? this.facilities,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  List<String> get facilitiesList {
    if (facilities == null || facilities!.isEmpty) return [];
    return facilities!.split(',').map((e) => e.trim()).toList();
  }
}
