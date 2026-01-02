class LoginRequestDto {
  final String email;
  final String password;
  String? deviceId;   
	String? deviceType;

  LoginRequestDto({
    required this.email,
    required this.password,
    this.deviceId,
    this.deviceType,
  });

  Map<String, String> toJson() {
    return {
      'email': email,
      'password': password,
      'deviceId': deviceId ?? '',
      'deviceType': deviceType ?? 'Android',
    }; 
  }

  factory LoginRequestDto.fromJson(Map<String, dynamic> json) {
    return LoginRequestDto(
      email: json['email'] as String,
      password: json['password'] as String,
      deviceId: json['deviceId'] as String?,
      deviceType: json['deviceType'] as String?,
    );
  }


}