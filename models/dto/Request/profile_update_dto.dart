class ProfileUpdateDto {
  final String fullName;
  final String phoneNumber;
  final String address;

  ProfileUpdateDto({
    required this.fullName,
    required this.phoneNumber,
    required this.address,
  });

  Map<String, String> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
    };
  }

  factory ProfileUpdateDto.fromJson(Map<String, dynamic> json) {
    return ProfileUpdateDto(
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      address: json['address'] as String,
    );
  }
}