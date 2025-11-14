import 'package:flutter/foundation.dart';

class DevEnvConf {
  static const bool showProductCode = true;
  static const AuthDevEnvConf auth = AuthDevEnvConf.TuBrands;
  static const bool showDevicePreview = false;
  static const bool useLocalProxy = kDebugMode && kIsWeb && false;
  static const bool useRandomSerialNumber = true;
}

enum AuthDevEnvConf {
  Demo,
  TuBrands,
  BillPayments,
  None,
}

const pageSize = 10;
