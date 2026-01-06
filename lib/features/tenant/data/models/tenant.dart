class Tenant {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final int roomId;
  final DateTime checkInDate;
  final DateTime? checkOutDate;
  final double? checkOutLatitude;
  final double? checkOutLongitude;
  final String? checkOutAddress;
  final String? ktpPhoto;
  final String? profilePhoto;
  final String? emergencyContact;
  final String? emergencyContactName;
  final DateTime? contractEndDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Tenant({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.roomId,
    required this.checkInDate,
    this.checkOutDate,
    this.checkOutLatitude,
    this.checkOutLongitude,
    this.checkOutAddress,
    this.ktpPhoto,
    this.profilePhoto,
    this.emergencyContact,
    this.emergencyContactName,
    this.contractEndDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'room_id': roomId,
      'check_in_date': checkInDate.toIso8601String(),
      'check_out_date': checkOutDate?.toIso8601String(),
      'check_out_latitude': checkOutLatitude,
      'check_out_longitude': checkOutLongitude,
      'check_out_address': checkOutAddress,
      'ktp_photo': ktpPhoto,
      'profile_photo': profilePhoto,
      'emergency_contact': emergencyContact,
      'emergency_contact_name': emergencyContactName,
      'contract_end_date': contractEndDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Tenant.fromMap(Map<String, dynamic> map) {
    return Tenant(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      roomId: map['room_id'] as int,
      checkInDate: DateTime.parse(map['check_in_date'] as String),
      checkOutDate: map['check_out_date'] != null
          ? DateTime.parse(map['check_out_date'] as String)
          : null,
      checkOutLatitude: map['check_out_latitude'] as double?,
      checkOutLongitude: map['check_out_longitude'] as double?,
      checkOutAddress: map['check_out_address'] as String?,
      ktpPhoto: map['ktp_photo'] as String?,
      profilePhoto: map['profile_photo'] as String?,
      emergencyContact: map['emergency_contact'] as String?,
      emergencyContactName: map['emergency_contact_name'] as String?,
      contractEndDate: map['contract_end_date'] != null
          ? DateTime.parse(map['contract_end_date'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Tenant copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    int? roomId,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    double? checkOutLatitude,
    double? checkOutLongitude,
    String? checkOutAddress,
    String? ktpPhoto,
    String? profilePhoto,
    String? emergencyContact,
    String? emergencyContactName,
    DateTime? contractEndDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Tenant(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      roomId: roomId ?? this.roomId,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      checkOutLatitude: checkOutLatitude ?? this.checkOutLatitude,
      checkOutLongitude: checkOutLongitude ?? this.checkOutLongitude,
      checkOutAddress: checkOutAddress ?? this.checkOutAddress,
      ktpPhoto: ktpPhoto ?? this.ktpPhoto,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      contractEndDate: contractEndDate ?? this.contractEndDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive => checkOutDate == null;
  
  int get daysUntilContractEnd {
    if (contractEndDate == null) return 0;
    return contractEndDate!.difference(DateTime.now()).inDays;
  }
}
