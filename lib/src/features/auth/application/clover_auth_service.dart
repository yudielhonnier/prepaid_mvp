import 'dart:developer';

import 'package:clover_sdk/clover_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/features/administration/serial_number/serial_number_service.dart';
import 'package:prepaid/src/features/auth/application/auth_service.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:prepaid/src/features/auth/repositories/merchant_identity_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clover_auth_service.g.dart';

@Riverpod(keepAlive: true)
CloverAuthService cloverAuthService(CloverAuthServiceRef ref) {
  return CloverAuthService(ref);
}

class CloverAuthService implements AuthInterface {
  CloverAuthService(this.ref);

  final Ref ref;

  @override
  Future<AuthData> restore() async {
    final repo = await ref.read(merchantIdentityRepositoryProvider.future);
    await SerialNumberDeviceIDRepository().getSerialNumber();
    var serialNumber = await ref.read(serialNumberProvider.future);

    if (kDebugMode) {
      switch (DevEnvConf.auth) {
        case AuthDevEnvConf.Demo:
          serialNumber =
              '12345678901'; // this is a random non valid serial number to trigger demo account
        case AuthDevEnvConf.BillPayments:
          serialNumber = 'D49524CCA9ED';
        case AuthDevEnvConf.TuBrands:
          serialNumber = 'D49524CCA9ED';
        default:
          break;
      }
    }
    try {
      final cloverId = kDebugMode ? null : await CloverSDK.getMerchantId();
      final results = await repo.getMerchantIdentity(
        serialNumber,
        cloverId,
      );

      if (results.merchantId == 834) {}

      return AuthDataClover(
        merchantId: results.merchantId,
        terminalId: results.terminalId,
        serialNumber: serialNumber,
      );
    } catch (e) {
      log('$e');
      return AuthDataClover(
        merchantId: -1,
        terminalId: 0,
        serialNumber: serialNumber,
      );
    }
  }

  @override
  Future<AuthData> login(
      {required String merchantId, required String password,}) {
    // TODO: implement login
    throw UnimplementedError();
  }

  @override
  Future<AuthData> logout() {
    // TODO: implement logout
    throw UnimplementedError();
  }
}
