class ShipmentStatus {
  static const notReady = 'NOT_READY';
  static const pending = 'PENDING';
  static const assigned = 'ASSIGNED';
  static const picked = 'PICKED';
  static const delivered = 'DELIVERED';
  static const failed = 'FAILED';
  static const returned = 'RETURNED';

  static String label(String? status) {
    switch (status) {
      case notReady:
        return 'Shop đang chuẩn bị';
      case pending:
        return 'Chờ shipper nhận';
      case assigned:
        return 'Shipper đã nhận đơn';
      case picked:
        return 'Đang giao';
      case delivered:
        return 'Đã giao thành công';
      case failed:
        return 'Giao thất bại';
      case returned:
        return 'Đã trả về shop';
      default:
        return 'Chưa có trạng thái';
    }
  }
}