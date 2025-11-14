import 'package:flutter/material.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_page_clover.dart';
import 'package:prepaid/src/features/auth/application/clover_auth_service.dart';
import 'package:prepaid/src/features/home/presentation/home_page_clover.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/clover_merchant_service.dart';
import 'package:prepaid/src/features/main_products/application/common_main_products_service.dart';
import 'package:prepaid/src/features/orders/service/clover_order_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clover_configuration.g.dart';

@Riverpod(keepAlive: true)
Configuration cloverConfiguration(CloverConfigurationRef ref) {
  return Configuration(
    pages: PagesConfiguration(
      homePage: const HomePageClover(),
      ordersPage: const OrdersPageClover(),
    ),
    services: ServiceConfiguration(
      auth: ref.read(cloverAuthServiceProvider),
      merchant: ref.read(cloverUpdateMerchantProvider),
      mainProducts: ref.read(commonMainProductsProvider),
      order: ref.read(cloverOrderProvider),
    ),
    toastListOverlayPosition: Alignment.bottomCenter,
    goRouter: ref.watch(routerCloverProvider),
    device: DeviceConfiguration(
      systemType: 3,
      role: 0,
      dontNeedPasswordValidation: false,
      dontNeedAdministrationFloatingActionButton: false,
      dontNeedHomePageAuthentication: false,
      needAdministrationAuthenticated: true,
      hasSerialNumber: true,
      hasTerminalId: true,
      sendEmailAndSms: false,
      sendEmailSupportDialog: false,
      sendEmailOrderDetail: false,
      printOrderDetail: false,
    ),
    executionOnlyMode: ExecutionOnlyModeConfiguration(defaultValue: false),
  );
}
