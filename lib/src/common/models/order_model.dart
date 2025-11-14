class OrderFilterModel {
  OrderFilterModel({
    required this.startDate,
    required this.endDate,
    required this.productCategory,
    required this.cashierName,
  });

  factory OrderFilterModel.fromJson(Map<String, dynamic> json) {
    return OrderFilterModel(
      startDate: json['startDate'] as DateTime,
      endDate: json['endDate'] as DateTime,
      productCategory: json['productCategory'] as String,
      cashierName: json['cashierName'] as String,
    );
  }

  final DateTime startDate;
  final DateTime endDate;
  final String? productCategory;
  final String? cashierName;

  OrderFilterModel copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? productCategory,
    String? cashierName,
  }) =>
      OrderFilterModel(
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        productCategory: productCategory ?? this.productCategory,
        cashierName: cashierName ?? this.cashierName,
      );
}

class OrderFilterPaxModel {
  OrderFilterPaxModel({
    required this.date,
  });

  factory OrderFilterPaxModel.fromJson(Map<String, dynamic> json) {
    return OrderFilterPaxModel(
      date: json['date'] as DateTime,
    );
  }

  final DateTime date;

  OrderFilterPaxModel copyWith({
    DateTime? date,
  }) =>
      OrderFilterPaxModel(
        date: date ?? this.date,
      );
}
