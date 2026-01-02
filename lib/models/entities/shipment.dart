class Shipment {
  String? shipmentID;
  int? shipperID;
  String? pickupAddress;
  String? deliveryAddress;
  String? recipientName;
  String? recipientPhone;
  int? status;
  DateTime? assignedAt;
  DateTime? pickedAt;
  DateTime? deliveredAt;
  String? failedReason;
  String? proofImages; // JSON array string
  String? notes;
  DateTime? createdAt;
  DateTime? updatedAt;
  double? shippingFee; 
  double? discountShipping; 
  double? finalFee; 
  double? payoutToShipper; 
  String? orderID;
  int? refundID;

  Shipment({
    this.shipmentID,
    this.shipperID,
    this.pickupAddress, 
    this.deliveryAddress,
    this.recipientName,
    this.recipientPhone,
    this.status,
    this.assignedAt,
    this.pickedAt,
    this.deliveredAt,
    this.failedReason,
    this.proofImages,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.shippingFee, 
    this.discountShipping, 
    this.finalFee, 
    this.payoutToShipper, 
    this.orderID,
    this.refundID
  });

  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment(
      shipmentID: json['shipmentID'] as String?,
      shipperID: json['shipperID'] as int?,
      pickupAddress: json['pickupAddress'] as String?,
      deliveryAddress: json['deliveryAddress'] as String?,
      recipientName: json['recipientName'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      status: json['status'] as int?,
      assignedAt: json['assignedAt'] != null ? DateTime.parse(json['assignedAt']) : null,
      pickedAt: json['pickedAt'] != null ? DateTime.parse(json['pickedAt']) : null,
      deliveredAt: json['deliveredAt'] != null ? DateTime.parse(json['deliveredAt']) : null,
      failedReason: json['failedReason'] as String?,
      proofImages: json['proofImages'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      shippingFee: (json['shippingFee'] as num?)?.toDouble(),
      discountShipping: (json['discountShipping'] as num?)?.toDouble(),
      finalFee: (json['finalFee'] as num?)?.toDouble(),
      payoutToShipper: (json['payoutToShipper'] as num?)?.toDouble(),
      orderID: json['orderID'] as String?,
      refundID: json['refundID'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shipmentID': shipmentID,
      'shipperID': shipperID,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'status': status,
      'assignedAt': assignedAt?.toIso8601String(),
      'pickedAt': pickedAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'failedReason': failedReason,
      'proofImages': proofImages,
      'notes': notes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'shippingFee': shippingFee,
      'discountShipping': discountShipping,
      'finalFee': finalFee,
      'payoutToShipper': payoutToShipper,
      'orderID': orderID,
      'refundID': refundID,
      };
  }
  }