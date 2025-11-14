import 'package:flutter/material.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_page_web.dart';
import 'package:prepaid/src/features/auth/application/common_auth_service.dart';
import 'package:prepaid/src/features/home/presentation/home_page_web.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/common_merchant_service.dart';
import 'package:prepaid/src/features/main_products/application/web_main_products_service.dart';
import 'package:prepaid/src/features/orders/service/web_order_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'web_configuration.g.dart';

@Riverpod(keepAlive: true)
Configuration webConfiguration(WebConfigurationRef ref) {
  return Configuration(
    pages: PagesConfiguration(
      homePage: const HomePageWeb(),
      ordersPage: const OrdersPageWeb(),
    ),
    services: ServiceConfiguration(
      auth: ref.read(commonAuthServiceProvider),
      merchant: ref.read(commonUpdateMerchantProvider),
      mainProducts: ref.read(webMainProductsProvider),
      order: ref.read(webOrderProvider),
    ),
    toastListOverlayPosition: Alignment.bottomRight,
    goRouter: ref.watch(routerWebProvider),
    device: DeviceConfiguration(
      systemType: 4,
      role: 2,
      dontNeedPasswordValidation: true,
      dontNeedAdministrationFloatingActionButton: true,
      dontNeedHomePageAuthentication: true,
      needAdministrationAuthenticated: false,
      hasSerialNumber: false,
      hasTerminalId: false,
      sendEmailAndSms: true,
      sendEmailSupportDialog: false,
      sendEmailOrderDetail: false,
      printOrderDetail: false,
    ),
    executionOnlyMode: ExecutionOnlyModeConfiguration(defaultValue: false),
  );
}
