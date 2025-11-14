import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transponder_service.g.dart';

@riverpod
class TollTransponderInquiryService extends _$TollTransponderInquiryService {
  @override
  Future<TransponderResponseModel?> build() async {
    return null;
  }

  Future<void> inquiryTransponder({
    required Product product,
    required String transporderNumber,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final api = ref.read<BsApi>(apiProvider);
        final auth = await ref.read(authControllerProvider.future);
        final response = await api.inquiryTollTransponder(
          transponder: TransponderRequestModel(
            transporderNumber: transporderNumber,
            productCode: product.inquiryId,
            carrierName: product.carrierName,
            merchantId: auth.merchantId,
            serialNumber: auth.serialNumber,
            terminalId: auth.terminalId,
            merchantPassword: auth.merchantPassword,
          ),
        );
        if (response.responseCode != 0) {
          throw response.responseDescription;
        }
        return response;
      },
    );
  }
}
