import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/features/products/bill_payments/repositories/biller_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'dependencies.g.dart';

@Riverpod(keepAlive: true)
FutureOr<BillerRepository> billerRepository(BillerRepositoryRef ref) async {
  final api = ref.watch<BsApi>(apiProvider);
  final localRepo = await ref.watch(billerLocalRepositoryProvider.future);
  return BillerRepository(
    api: api,
    localRepository: localRepo,
  );
}
