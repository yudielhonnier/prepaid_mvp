import 'package:clover_sdk/clover_sdk.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'merchant_info_service.g.dart';

class MerchantInfoData {
  const MerchantInfoData({
    this.name,
    this.phone,
    this.email,
    this.address,
    this.zipCode,
    this.state,
    this.city,
    this.abaNumber,
    this.ddaNumber,
    this.mid,
    this.deviceId,
    this.supportEmail,
  });

  final String? name;
  final String? phone;
  final String? email;
  final String? address;
  final String? zipCode;
  final String? state;
  final String? city;
  final String? abaNumber;
  final String? ddaNumber;
  final String? mid;
  final String? deviceId;
  final String? supportEmail;

  @override
  String toString() {
    return '''
Name: $name,
Phone: $phone,
Email: $email,
Address: $address,
ZipCode: $zipCode,
State: $state,
City: $city,
AbaNumber: $abaNumber,
DdaNumber: $ddaNumber,
Mid: $mid,
DeviceId: $deviceId,
SupportEmail: $supportEmail,
''';
  }
}

@riverpod
Future<MerchantInfoData> getMerchantInfo(GetMerchantInfoRef ref) async {
  final merchantInfo = await CloverSDK.getMerchantInfo();

  return MerchantInfoData(
    name: merchantInfo['name'] as String?,
    phone: merchantInfo['phone'] as String?,
    email: merchantInfo['email'] as String?,
    address: merchantInfo['address'] as String?,
    zipCode: merchantInfo['zipCode'] as String?,
    state: merchantInfo['state'] as String?,
    city: merchantInfo['city'] as String?,
    abaNumber: merchantInfo['abaNumber'] as String?,
    ddaNumber: merchantInfo['ddaNumber'] as String?,
    mid: merchantInfo['mid'] as String?,
    deviceId: merchantInfo['deviceId'] as String?,
  );
}
