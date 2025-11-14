import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'merchant_identity_repository.g.dart';

@Riverpod(keepAlive: true)
FutureOr<MerchantIdentityRepository> merchantIdentityRepository(
  MerchantIdentityRepositoryRef ref,
) {
  final api = ref.watch<PrepaidUpdateApi>(updateApiProvider);
  return MerchantIdentityRepository(
    api: api,
  );
}

class MerchantIdentityRepository {
  MerchantIdentityRepository({
    required this.api,
  });

  final PrepaidUpdateApi api;

  Future<MerchantTerminalReleaseDetail> getMerchantIdentity(
    String serialNumber,
    String? cloverId,
  ) async {
    final results = await api.getMerchantIdentity(
      serialNumber: serialNumber,
      versionNumber: '',
    );

    return results;
  }
}
