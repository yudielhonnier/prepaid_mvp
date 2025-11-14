import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/merchant.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/update_merchant_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'common_merchant_service.g.dart';

@riverpod
CommonMerchantService commonUpdateMerchant(CommonUpdateMerchantRef ref) {
  return CommonMerchantService(ref);
}

class CommonMerchantService implements MerchantInterface {
  CommonMerchantService(this.ref);

  final Ref ref;

  @override
  Future<void> save() async {
    final merchantRepository =
        await ref.read(merchantLocalRepositoryProvider.future);

    final auth = await ref.watch(authControllerProvider.future);
    final api = ref.read<BsApi>(apiProvider);
    final settings = await api.getSettings(
      request: GetSettingsModel(
        merchantId: auth.merchantId,
        merchantPassword: auth.merchantPassword,
      ),
    );
    await merchantRepository.save(
      Merchant(
        merchantId: auth.merchantId,
        canReleaseOrders: 1,
        tax: settings.data?.tax ?? 0,
        terminalId: -1,
      ),
    );
  }
}
