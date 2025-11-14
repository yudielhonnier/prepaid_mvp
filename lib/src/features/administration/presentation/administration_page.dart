import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/features/administration/presentation/administration_page_clover.dart';

class AdministrationPage extends ConsumerWidget {
  const AdministrationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AdministrationPageClover();
    // final configuration = ref.watch(getConfigurationProvider);
    // switch (device) {
    //   case Device.Clover:
    //     return const AdministrationPageClover();
    //   case Device.Web:
    //     return const AdministrationPageWeb();
    // }
  }
}
