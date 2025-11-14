import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_service.g.dart';

@riverpod
class TollDocumentInquiryService extends _$TollDocumentInquiryService {
  @override
  Future<DocumentResponseModel?> build() async {
    return null;
  }

  Future<void> inquiryDocument({
    required String licensePlate,
    required String documentNumber,
    required Product product,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () async {
        final api = ref.read<BsApi>(apiProvider);
        final auth = await ref.read(authControllerProvider.future);
        final response = await api.inquiryTollDocument(
          document: DocumentRequestModel(
            licensePlate: licensePlate,
            documentNumber: documentNumber,
            productCode: product.inquiryId,
            carrierName: product.carrierName,
            merchantId: auth.merchantId,
            serialNumber: auth.serialNumber,
            merchantPassword: auth.merchantPassword,
            terminalId: auth.terminalId,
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
