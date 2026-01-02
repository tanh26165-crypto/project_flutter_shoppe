class AuthResponseDto {
  final String accessToken;
  final String refreshToken;
  final int userId;
  final List<String>? roles;
  final DateTime? expiresAt;

  AuthResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    this.roles,
    this.expiresAt,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      userId: json['userId'] ?? 0,
      roles: (json['roles'] as List<dynamic>?)
          ?.map((role) => role.toString())
          .toList(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'])
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'userId': userId,
      'roles': roles,
      'startDate': expiresAt?.toIso8601String(),
    };
  }  
}