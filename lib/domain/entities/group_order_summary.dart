class GroupOrderSummary {
  final int orderCount;
  final int totalItemCount;
  final double totalAmount;
  final Map<String, double> orderTotalsByUserId;

  const GroupOrderSummary({
    required this.orderCount,
    required this.totalItemCount,
    required this.totalAmount,
    required this.orderTotalsByUserId,
  });
}