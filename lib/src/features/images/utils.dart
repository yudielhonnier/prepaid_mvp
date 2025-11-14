import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/models/carrier.dart';
import 'package:prepaid/src/common/models/grouper.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/utils/contants.dart';

class ImageUtils {
  static String baseUrl = DevEnvConf.useLocalProxy
      ? '${DevCorsApi.updateUrl}/api/images/'
      : 'https://prepaidupdate.blackstoneonline.com/api/images/';
  static String getProductImageName(String productCode) {
    return '$productCode.png';
  }

  static String getCarrierImageName(String carrierName) {
    final normalizedCarrierName = carrierName
        .trim()
        .replaceAll(' ', '_')
        .replaceAll('&', '_')
        .toUpperCase();

    return 'IMG_$normalizedCarrierName.png';
  }

  static String getGrouperImageName(int grouperId) {
    return 'GROUP_$grouperId.png';
  }

  static String getProductImageUrl(String productCode) {
    return '$baseUrl${nameWithoutExtension(getProductImageName(productCode))}';
  }

  static String getCarrierImageUrl(String carrierName) {
    return '$baseUrl${nameWithoutExtension(getCarrierImageName(carrierName))}';
  }

  static String getGrouperImageUrl(int grouperId) {
    return '$baseUrl${nameWithoutExtension(getGrouperImageName(grouperId))}';
  }

  static String nameWithoutExtension(String name) {
    return name.split('.').first;
  }

  static String nameToUrl(String name) {
    return '$baseUrl${nameWithoutExtension(name)}';
  }
}

extension ProductImageX on Product {
  String get imageName {
    return ImageUtils.getProductImageName(code);
  }
}

extension CarrierImageX on Carrier {
  String get imageName {
    return ImageUtils.getCarrierImageName(name);
  }
}

extension GrouperImageX on Grouper {
  String get imageName {
    return ImageUtils.getGrouperImageName(grouperId);
  }
}
