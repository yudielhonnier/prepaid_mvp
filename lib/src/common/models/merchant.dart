// ignore_for_file: public_member_api_docs, sort_constructors_first
class Merchant {
  Merchant(
      {required this.merchantId,
      required this.terminalId,
      required this.canReleaseOrders,
      required this.tax,
      this.allowExecutionOnlyMode = false});

  int merchantId;
  int terminalId;
  int canReleaseOrders;
  double tax;
  bool allowExecutionOnlyMode;
}
