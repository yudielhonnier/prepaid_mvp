import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/merchant.dart';
import 'package:prepaid/src/common/utils/package_info_service.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/update_merchant_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clover_merchant_service.g.dart';

@riverpod
CloverMerchantService cloverUpdateMerchant(CloverUpdateMerchantRef ref) {
  return CloverMerchantService(ref);
}

class CloverMerchantService implements MerchantInterface {
  CloverMerchantService(this.ref);

  final Ref ref;

  @override
  Future<void> save() async {
    final merchantRepository =
        await ref.read(merchantLocalRepositoryProvider.future);

    final auth = await ref.watch(authControllerProvider.future);
    final prepaidApi = ref.read<PrepaidUpdateApi>(updateApiProvider);
    final appInfo = await ref.read(getPackageInfoProvider.future);
    final merchant = await prepaidApi.getMerchantIdentity(
      serialNumber: auth.serialNumber,
      versionNumber: appInfo.version,
    );
    await merchantRepository.save(
      Merchant(
        merchantId: auth.merchantId,
        canReleaseOrders: merchant.canReleaseOrders ?? 0,
        tax: merchant.tax,
        terminalId: merchant.terminalId,
      ),
    );
  }
}
