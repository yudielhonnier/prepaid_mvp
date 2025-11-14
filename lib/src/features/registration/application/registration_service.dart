import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/registration/application/forms/account_form.dart';
import 'package:prepaid/src/features/registration/application/forms/bill_payment_application_form.dart';
import 'package:prepaid/src/features/registration/application/forms/billing_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'registration_service.g.dart';

@Riverpod(keepAlive: true)
class RegistrationService extends _$RegistrationService {
  @override
  Future<bool> build() async {
    return false;
  }

  Future<void> register(
    RegisterAccountData account,
    BillingData billing,
    BillPaymentApplicationData? billpayment,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final identityApi = ref.read<IdentityApi>(identityApiProvider);
      final blackstoneApi = ref.read<BlackstoneApi>(blackstoneApiProvider);
      final bsApi = ref.read<BsApi>(apiProvider);

      final auth = await ref.read(authControllerProvider.future);

      final token = await identityApi.postGenerateToken(
        grantType: 'client_credentials',
        clientId: 'prepaid.clover',
        clientSecret: 'bmWXmS8AN4KYMseRCWDQ4b3dEXHm5z',
        scope: 'bsapi',
      );

      final lead = AccountInformationRequestModel(
        agentId: 0,
        merchantId: 0,
        businessName: account.businessName,
        contactName: account.personName,
        email: account.email,
        phone: account.phoneNumber.nsn,
        resaleCertificate: account.resaleCertificate,
        zip: account.zipCode.toString(),
        paymentType: PaymentTypeEnum.ACH, // fixed
        source: EAppSource.PpmClover,
        serialNumber: auth.serialNumber,
        appRegistrationOrigin: '',
        salesStage: '',
        address: '',
        city: '',
        state: '',
        country: '',
        promoCode: 0,
      );

      try {
        await blackstoneApi.createMerchant(
          authorization: '${token.tokenType} ${token.accessToken}',
          merchant: CreateMerchantRequestModel(
            account: AuthorizeACHRequestModel(
              account: BankAccountModel(
                accountNumber: billing.accountNumber.toString(),
                routingNumber: billing.abaRoutingNumber.toString(),
                accountType: '',
                checkNumber: '',
              ),
              serialNumber: auth.serialNumber,
            ),
            lead: lead,
          ),
        );

        final newAuth = await ref.refresh(authControllerProvider.future);

        if (billpayment == null) {
          return true;
        }

        await bsApi.startBillPaymentApplication(
          application: BillpaymentRegistrationRequestModel(
            merchantId: newAuth.merchantId,
            serialNumber: newAuth.serialNumber,
            terminalId: newAuth.terminalId,
            merchantPassword: newAuth.merchantPassword,
            socialSecurityNumber: billpayment.ssn,
          ),
        );
        return true;
      } catch (e) {
        await blackstoneApi.addMerchantLeadInformation(
          authorization: '${token.tokenType} ${token.accessToken}',
          lead: lead,
        );
        throw Exception('There was an error creating the account');
      }
    });
  }
}
