class RefundRequest {
   int? refundId;
     String? orderId;
     int? paymentId;
     int? buyerId;
     int shopId;
     double amount;
     String reason;
     String status;
     String? evidence;
     DateTime createdAt;
     DateTime? updatedAt;
     DateTime? processDate;
     String? refundType;
     String? notes;
     double? originalAmount;
     String? history;
     String? refundMethod;
     int? processedBy;
     DateTime? adminApprovedAt;
     DateTime? adminRejectedAt;
     String? adminNotes;
     int? processedByAdmin;
     DateTime? shopRejectedAt;


    RefundRequest({
       this.refundId,
       this.orderId,
       this.paymentId,
       this.buyerId,
       required this.shopId,
       required this.amount,
       required this.reason,
       required this.status,
       this.evidence,
       required this.createdAt,
       this.updatedAt,
       this.processDate,
       this.refundType,
       this.notes,
       this.originalAmount,
       this.history,
       this.refundMethod,
       this.processedBy,
       this.adminApprovedAt,
       this.adminRejectedAt,
       this.adminNotes,
       this.processedByAdmin,
       this.shopRejectedAt,
     });

    factory RefundRequest.fromJson(Map<String, dynamic> json) {
       return RefundRequest(
         refundId: json['refundId'],
         orderId: json['orderId'],
         paymentId: json['paymentId'],
         buyerId: json['buyerId'],
         shopId: json['shopId'],
         amount: (json['amount'] as num).toDouble(),
         reason: json['reason'],
         status: json['status'],
         evidence: json['evidence'],
         createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
         updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
         processDate: json['processDate'] != null ? DateTime.parse(json['processDate']) : null,
         refundType: json['refundType'],
         notes: json['notes'],
         originalAmount: (json['originalAmount'] as num?)?.toDouble(),
         history: json['history'],
         refundMethod: json['refundMethod'],
         processedBy: json['processedBy'],
         adminApprovedAt: json['adminApprovedAt'] != null ? DateTime.parse(json['adminApprovedAt']) : null,
         adminRejectedAt: json['adminRejectedAt'] != null ? DateTime.parse(json['adminRejectedAt']) : null,
         adminNotes: json['adminNotes'],
         processedByAdmin: json['processedByAdmin'],
         shopRejectedAt: json['shopRejectedAt'] != null ? DateTime.parse(json['shopRejectedAt']) : null,
       );
     }

     Map<String, dynamic> toJson() {
       return {
         'refundId': refundId,
         'orderId': orderId,
         'paymentId': paymentId,
         'buyerId': buyerId,
         'shopId': shopId,
         'amount': amount,
         'reason': reason,
         'status': status,
         'evidence': evidence,
         'createdAt': createdAt?.toIso8601String(),
         'updatedAt': updatedAt?.toIso8601String(),
         'processDate': processDate?.toIso8601String(),
         'refundType': refundType,
         'notes': notes,
         'originalAmount': originalAmount,
         'history': history,
         'refundMethod': refundMethod,
         'processedBy': processedBy,
         'adminApprovedAt': adminApprovedAt?.toIso8601String(),
         'adminRejectedAt': adminRejectedAt?.toIso8601String(),
         'adminNotes': adminNotes,
         'processedByAdmin': processedByAdmin,
         'shopRejectedAt': shopRejectedAt?.toIso8601String(),
       };
     }
}