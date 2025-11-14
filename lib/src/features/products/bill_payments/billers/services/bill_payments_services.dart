// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:developer';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/bill_payment_application/application/bill_registration_service.dart';
import 'package:prepaid/src/features/products/bill_payments/repositories/dependencies.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bill_payments_services.g.dart';

@riverpod
Future<List<BillerModel>> getLastBillers(GetLastBillersRef ref) async {
  final repository = await ref.watch(billerRepositoryProvider.future);
  ref.watch(getBillpaymentMerchantStatusProvider);
  final auth = await ref.watch(authControllerProvider.future);
  final billers = await repository.getLastBillers(auth);
  return billers;
}

@riverpod
Future<List<BillerModel>> getSearchBillers(
  GetSearchBillersRef ref,
  String search,
) async {
  final repository = await ref.watch(billerRepositoryProvider.future);
  final auth = await ref.watch(authControllerProvider.future);
  final billers = await repository.getBillers(search, auth);
  return billers;
}

@riverpod
Future<List<BillerModel>> getBillers(GetBillersRef ref) async {
  final search = ref.watch(billerSeatchFilterControllerProvider);
  try {
    if (search.isEmpty) {
      return ref.watch(getLastBillersProvider.future);
    } else {
      return ref.watch(getSearchBillersProvider(search).future);
    }
  } catch (e) {
    log(e.toString());
    return [];
  }
}

@riverpod
class BillerSeatchFilterController extends _$BillerSeatchFilterController {
  @override
  String build() {
    return '';
  }

  // ignore: use_setters_to_change_properties
  void setFilter(String filter) {
    state = filter;
  }
}

@riverpod
List<BillerModel> getFilteredBillers(
  GetFilteredBillersRef ref,
  List<BillerModel> billers,
) {
  final filters = ref.watch(billerFilterControllerProvider(billers));

  final filteredBillers = billers.where((biller) {
    final billerTags = parseTags(biller.tag);
    return billerTags.any((tag) => filters.isActive(tag));
  }).toList();

  filteredBillers.sort((a, b) => a.name.compareTo(b.name));

  return filteredBillers;
}

class BillerFilterState {
  BillerFilterState({
    required this.tags,
    required this.all,
  });
  final Map<String, bool> tags;
  final bool all;

  bool isActive(String tag) {
    return tags.containsKey(tag) && tags[tag]! || all;
  }

  BillerFilterState copyWith({
    Map<String, bool>? tags,
    bool? all,
  }) {
    return BillerFilterState(
      tags: tags ?? this.tags,
      all: all ?? this.all,
    );
  }
}

@riverpod
class BillerFilterController extends _$BillerFilterController {
  @override
  BillerFilterState build(List<BillerModel> billers) {
    final categories = billers
        .map((e) => e.tag)
        .expand((tags) => parseTags(tags))
        .toSet()
        .toList();
    categories.sort();
    final tags = {for (final tag in categories) tag: false};
    return BillerFilterState(all: true, tags: tags);
  }

  void setAll() {
    final inactiveTags = state.tags.map((key, value) => MapEntry(key, false));
    state = state.copyWith(all: true, tags: inactiveTags);
  }

  // ignore: use_setters_to_change_properties
  void setFilter(String filter, bool value) {
    final tags = state.tags;
    if (tags.containsKey(filter)) {
      tags[filter] = value;

      if (!value) {
        if (tags.values.every((active) => !active)) {
          setAll();
          return;
        }
      } else {
        if (tags.values.every((active) => active)) {
          setAll();
          return;
        }
      }

      state = state.copyWith(all: false, tags: tags);
    }
  }
}

Set<String> parseTags(String tags) {
  return tags.split('/').map((e) => e.toLowerCase()).toSet();
}

// TODO: Fix this to use the new API
@riverpod
Future<BillerModel> getBiller(
  GetBillerRef ref, {
  required String productId,
}) async {
  final repository = await ref.watch(billerRepositoryProvider.future);
  final auth = await ref.watch(authControllerProvider.future);
  final billers = await repository.getLastBillers(auth);

  final biller = billers
      .where(
        (element) => element.productId == productId,
      )
      .firstOrNull;

  if (biller == null) {
    throw Exception('Biller not found');
  }

  return biller;
}
