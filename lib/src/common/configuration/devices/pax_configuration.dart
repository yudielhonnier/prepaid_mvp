import 'package:flutter/material.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_page_clover.dart';
import 'package:prepaid/src/features/auth/application/common_auth_service.dart';
import 'package:prepaid/src/features/home/presentation/home_page_pax.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/common_merchant_service.dart';
import 'package:prepaid/src/features/main_products/application/common_main_products_service.dart';
import 'package:prepaid/src/features/orders/service/pax_order_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pax_configuration.g.dart';

@Riverpod(keepAlive: true)
Configuration paxConfiguration(PaxConfigurationRef ref) {
  return Configuration(
    pages: PagesConfiguration(
      homePage: const HomePagePax(),
      ordersPage: const OrdersPageClover(),
    ),
    services: ServiceConfiguration(
      auth: ref.read(commonAuthServiceProvider),
      merchant: ref.read(commonUpdateMerchantProvider),
      mainProducts: ref.read(commonMainProductsProvider),
      order: ref.read(paxOrderProvider),
    ),
    toastListOverlayPosition: Alignment.bottomCenter,
    goRouter: ref.watch(routerPaxProvider),
    device: DeviceConfiguration(
      systemType: 6,
      role: 89,
      dontNeedPasswordValidation: true,
      dontNeedAdministrationFloatingActionButton: true,
      dontNeedHomePageAuthentication: true,
      needAdministrationAuthenticated: false,
      hasSerialNumber: false,
      hasTerminalId: false,
      sendEmailAndSms: true,
      sendEmailSupportDialog: true,
      sendEmailOrderDetail: true,
      printOrderDetail: true,
    ),
    executionOnlyMode: ExecutionOnlyModeConfiguration(defaultValue: true),
  );
}
