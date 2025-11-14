import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/auth_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/biller_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/locked_access_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/merchant_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/preferences_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/product_grouper_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/product_index_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/product_repository.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dependencies.g.dart';

@Riverpod(keepAlive: true)
AppDriftDb appDriftDb(AppDriftDbRef ref) {
  return AppDriftDb();
}

@Riverpod(keepAlive: true)
Future<BillerLocalRepository> billerLocalRepository(
  BillerLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = BillerDbHandler(db: db);
  return BillerLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<AuthLocalRepository> authLocalRepository(
  AuthLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = AuthDbHandler(db: db);
  return AuthLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<AuthNewDbHandler> authNewLocalRepository(
  AuthNewLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  return AuthNewDbHandler(db: db);
}

@Riverpod(keepAlive: true)
Future<MerchantLocalRepository> merchantLocalRepository(
  MerchantLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = MerchantDbHandler(db: db);
  return MerchantLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<PreferencesLocalRepository> preferencesLocalRepository(
  PreferencesLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = PreferencesDbHandler(db: db);
  return PreferencesLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<ProductLocalRepository> productLocalRepository(
  ProductLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = ProductDbHandler(db: db);
  return ProductLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<ProductGrouperLocalRepository> productGroupLocalRepository(
  ProductGroupLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = ProductGrouperDbHandler(db: db);
  return ProductGrouperLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<ProductIndexLocalRepository> productIndexLocalRepository(
  ProductIndexLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = ProductIndexDbHandler(db: db);
  return ProductIndexLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<AppConfigurationLocalRepository> appConfigurationLocalRepository(
  AppConfigurationLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = AppConfigurationDbHandler(db: db);
  return AppConfigurationLocalRepository(dbHandler: dbHandler);
}

@Riverpod(keepAlive: true)
Future<LockAccessLocalRepository> lockAccessLocalRepository(
  LockAccessLocalRepositoryRef ref,
) async {
  final db = ref.watch(appDriftDbProvider);
  final dbHandler = LockAccessDbHandler(db: db);
  return LockAccessLocalRepository(dbHandler: dbHandler);
}
