class ProductTotals {
  const ProductTotals({
    required this.amount,
    required this.tax,
    required this.fee,
    this.feeType = 0,
    this.taxType = 0,
  });

  final double tax;
  final int taxType;
  final double fee;
  final int feeType;
  final double amount;

  double get taxTotal => taxType == 0 ? (amount * tax) / 100 : tax;
  double get feeTotal => feeType == 0 ? (amount * fee) / 100 : fee;

  double get total {
    double total = amount;

    total += feeTotal;
    total += taxTotal;

    return total;
  }
}
