// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/local/repositories/local_repository.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';

class BillerRepository {
  BillerRepository({
    required this.api,
    required this.localRepository,
  });

  final BsApi api;
  final LocalRepository<String, BillerModel> localRepository;

  Future<List<BillerModel>> getLastBillers(AuthData auth) async {
    final localBillers = await localRepository.getMany();

    if (localBillers.isNotEmpty) return localBillers;

    final lastBillers = await api.getLastBillers(
      auth: AuthorizedRequestModel(
        merchantId: auth.merchantId,
        serialNumber: auth.serialNumber,
        terminalId: auth.terminalId,
        merchantPassword: auth.merchantPassword,
      ),
    );

    final List<BillerModel> billers = [];

    for (final biller in lastBillers.data!) {
      billers.addAll(biller.data);
    }

    final Set<String> productIds = {};

    billers.removeWhere((item) {
      if (productIds.contains(item.productId)) return true;
      productIds.add(item.productId);
      return false;
    });

    billers.sort((a, b) => a.name.compareTo(b.name));

    await localRepository.saveMany(
      billers,
    );

    return billers;
  }

  Future<List<BillerModel>> getBillers(String search, AuthData auth) async {
    final billersResponse = await api.getBillerProducts(
      search: ProductsByNameRequestModel(
        merchantId: auth.merchantId,
        serialNumber: auth.serialNumber,
        terminalId: auth.terminalId,
        name: search,
        merchantPassword: auth.merchantPassword,
      ),
    );

    final List<BillerModel> billers = billersResponse.data ?? [];

    final Set<String> productIds = {};

    billers.removeWhere((item) {
      if (productIds.contains(item.productId)) return true;
      productIds.add(item.productId);
      return false;
    });

    billers.sort((a, b) => a.name.compareTo(b.name));

    return billers;
  }
}
