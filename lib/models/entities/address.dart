class Address {
    final String? id;  // id của địa chỉ, để dễ cập nhật
	  final String? street;
	  final String? wardCode;
	  final String? wardName;
	  final String? districtId;
	  final String? districtName;
	  final String? provinceId;
	  final String? provinceName;
	  final String? phone;

    Address({
      this.id,
      this.street,
      this.wardCode,
      this.wardName,
      this.districtId,
      this.districtName,
      this.provinceId,
      this.provinceName,
      this.phone,
    });

    factory Address.fromJson(Map<String, dynamic> json) {
      return Address(
        id: json['id'] as String?,
        street: json['street'] as String?,
        wardCode: json['wardCode'] as String?,
        wardName: json['wardName'] as String?,
        districtId: json['districtId'] as String?,
        districtName: json['districtName'] as String?,
        provinceId: json['provinceId'] as String?,
        provinceName: json['provinceName'] as String?,
        phone: json['phone'] as String?,
      );
    }
    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'street': street,
        'wardCode': wardCode,
        'wardName': wardName,
        'districtId': districtId,
        'districtName': districtName,
        'provinceId': provinceId,
        'provinceName': provinceName,
        'phone': phone,
      };
    }
}