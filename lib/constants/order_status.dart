class OrderStatusString {
  static const String all = 'ALL';
  static const String unpaid = 'UNPAID';
  static const String pending = 'PENDING';
  static const String processing = 'PROCESSING';
  static const String shipped = 'SHIPPED';
  static const String cancelled = 'CANCELLED';
  static const String delivered = 'DELIVERED';
  static const String refunded = 'REFUNDED';

  static const List<String> tabs = [
    all,
    unpaid,
    pending,
    processing,
    shipped,
    delivered,
  ];

  static String label(String status) {
    switch (status) {
      case unpaid:
        return 'Chờ thanh toán';
      case pending:
        return 'Chờ lấy hàng';
      case processing:
        return 'Đang xử lý';
      case shipped:
        return 'Đang giao';
      case delivered:
        return 'Đã giao';
      case cancelled:
        return 'Đã huỷ';
      case refunded:
        return 'Hoàn tiền';
      default:
        return 'Tất cả';
    }
  }
}