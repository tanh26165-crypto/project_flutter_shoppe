class User {
  final int? userId;
  final String? roleId;
  final String fullName;
  final String email;
  final String? passwordHash;
  final String? addresses;
  final String? phoneNumber;
  final int? status;
  final String? image;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.userId,
    this.roleId,
    required this.fullName,
    required this.email,
    this.passwordHash,
    this.addresses,
    this.phoneNumber,
    this.status,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      roleId: json['roleId'],
      fullName: json['fullName'],
      email: json['email'],
      passwordHash: json['passwordHash'],
      addresses: json['addresses'],
      phoneNumber: json['phoneNumber'],
      status: json['status'],
      image: json['image'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'roleId': roleId,
      'fullName': fullName,
      'email': email,
      'passwordHash': passwordHash,
      'addresses': addresses,
      'phoneNumber': phoneNumber,
      'status': status,
      'image': image,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
