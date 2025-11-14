import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/grouper.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'grouper_services.g.dart';

@Riverpod(keepAlive: true)
Future<List<Grouper>> getProductGroupers(GetProductGroupersRef ref) async {
  final grouperRepo =
      await ref.watch(productGroupLocalRepositoryProvider.future);
  final grouper = await grouperRepo.getMany();
  return grouper;
}

@Riverpod(keepAlive: true)
Future<List<Grouper>> getProductGroupersBy(
  GetProductGroupersByRef ref, {
  String? pattern,
  int? groupId,
  String? countryCode2,
  String? countryCode3,
}) async {
  final grouper = await ref.watch(getProductGroupersProvider.future);

  final filteredGroupers = grouper.where((grouper) {
    bool passed = true;
    if (pattern != null && pattern.isNotEmpty) {
      passed &= grouper.name.toLowerCase().contains(pattern.toLowerCase());
    }
    if (groupId != null) {
      passed &= grouper.grouperId == groupId;
    }
    if (countryCode3 != null) {
      passed &= grouper.countryCode3 == countryCode3;
    }
    if (countryCode2 != null) {
      passed &= grouper.countryCode2 == countryCode2;
    }
    return passed;
  });

  return filteredGroupers.toList();
}

@Riverpod(keepAlive: true)
Future<Grouper> getProductGrouper(
  GetProductGrouperRef ref, {
  int? groupId,
}) async {
  final grouper = await ref.watch(getProductGroupersProvider.future);

  return grouper.firstWhere((grouper) {
    return grouper.grouperId == groupId;
  });
}
