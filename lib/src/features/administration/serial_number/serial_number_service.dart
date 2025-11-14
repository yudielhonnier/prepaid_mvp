import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mac_address/mac_address.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'serial_number_service.g.dart';

@Riverpod(keepAlive: true)
Future<String> serialNumber(SerialNumberRef ref) async {
  return SerialNumberRepository().getSerialNumber();
}

class SerialNumberRepository {
  Future<String> getSerialNumber() async {
    if (kDebugMode && DevEnvConf.useRandomSerialNumber) {
      return const Uuid().v4().substring(0, 12);
    }

    if (kIsWeb) {
      return '0';
    }

    // Get the serial number from the mac address
    final macSerialNumber =
        await SerialNumberMacAddressRepository().getSerialNumber();
    // If the mac address is not the default, return it
    if (macSerialNumber != '020000000000') {
      return macSerialNumber;
    }
    // Get the serial number from the device id
    return await SerialNumberDeviceIDRepository().getSerialNumber();
  }
}

class SerialNumberMacAddressRepository {
  Future<String> getSerialNumber() async {
    final macAddress = await GetMac.macAddress;
    return macAddress.replaceAll(':', '');
  }
}

class SerialNumberDeviceIDRepository {
  Future<String> getSerialNumber() async {
    final deviceInfo = await DeviceInfoPlugin().androidInfo;
    return deviceInfo.serialNumber;
  }
}
