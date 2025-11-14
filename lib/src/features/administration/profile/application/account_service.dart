// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/merchant.dart';
import 'package:prepaid/src/common/utils/package_info_service.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_service.g.dart';

@riverpod
Future<AccountData> getAccountData(GetAccountDataRef ref) async {
  // wait for all dependencies to be ready
  await ref.watch(initializationServiceProvider.future);

  final auth = await ref.watch(authControllerProvider.future);
  final merchant = await ref.watch(merchantServiceProvider.future);
  final packageInfo = await ref.watch(getPackageInfoProvider.future);
  final appConfigRepo =
      await ref.watch(appConfigurationLocalRepositoryProvider.future);
  final appConfig = await appConfigRepo.get();

  return AccountData(
    auth: auth,
    merchant: merchant!,
    version: packageInfo.version,
    lastUpdate: appConfig!.lastUpdate!,
  );
}

class AccountData {
  AccountData({
    required this.auth,
    required this.merchant,
    required this.version,
    required this.lastUpdate,
  });
  final AuthData auth;
  final Merchant merchant;
  final String version;
  final DateTime lastUpdate;
}
