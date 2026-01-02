class Shipper {
  int? shipperID;
	int? userID;
	 String? fullName;
	 String? phoneNumber;
	 int? status; // 1: Active, 2: Inactive
	 bool isAvailable; // true: rảnh, false: đang giao
	 int? totalDeliveries;
	 double? rating;
	 DateTime? createdAt;
	 DateTime? updatedAt;

   Shipper({
    this.shipperID,
    this.userID,
    this.fullName,
    this.phoneNumber,
    this.status,
    this.isAvailable = true,
    this.totalDeliveries,
    this.rating,
    this.createdAt,
    this.updatedAt, });

  factory Shipper.fromJson(Map<String, dynamic> json) {
    return Shipper( 
      shipperID: json['shipperID'] as int?,
      userID: json['userID'] as int?,
      fullName: json['fullName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      status: json['status'] as int?,
      isAvailable: json['isAvailable'] as bool? ?? true,
      totalDeliveries: json['totalDeliveries'] as int?,
      rating: (json['rating'] as num?)?.toDouble(),
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );  
  }

  Map<String, dynamic> toJson() {
    return {
      'shipperID': shipperID,
      'userID': userID,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'status': status,
      'isAvailable': isAvailable,
      'totalDeliveries': totalDeliveries,
      'rating': rating,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
	 
}