class HistoryShipment {
  int? historyID;
  String? shipmentID;
  int? status;
  String? description;
  int? updatedBy;
  DateTime? createdAt;

  HistoryShipment({
    this.historyID,
    this.shipmentID,
    this.status,
    this.description,
    this.updatedBy,
    this.createdAt,
  });

  factory HistoryShipment.fromJson(Map<String, dynamic> json) {
    return HistoryShipment(
      historyID: json['historyID'] as int?,
      shipmentID: json['shipmentID'] as String?,
      status: json['status'] as int?,
      description: json['description'] as String?,
      updatedBy: json['updatedBy'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'historyID': historyID,
      'shipmentID': shipmentID,
      'status': status,
      'description': description,
      'updatedBy': updatedBy,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
