// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_service.g.dart';

@riverpod
FutureOr<List<MerchantCatalogModel>> getMerchantCatelog(
  GetMerchantCatelogRef ref,
) async {
  final api = ref.watch<BsApi>(apiProvider);
  final auth = await ref.watch(authControllerProvider.future);

  final response = await api.getMerchantCatalog(
    auth: AuthorizedRequestModel(
      merchantId: auth.merchantId,
      serialNumber: auth.serialNumber,
      terminalId: auth.terminalId,
      merchantPassword: auth.merchantPassword,
    ),
  );

  return response.data;
}
