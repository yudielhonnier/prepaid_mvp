import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/src/common/configuration/devices/clover_configuration.dart';
import 'package:prepaid/src/common/configuration/devices/pax_configuration.dart';
import 'package:prepaid/src/common/configuration/devices/web_configuration.dart';
import 'package:prepaid/src/features/auth/application/auth_service.dart';
import 'package:prepaid/src/features/initialization/update_merchant_service/update_merchant_service.dart';
import 'package:prepaid/src/features/main_products/application/main_products.dart';
import 'package:prepaid/src/features/orders/service/order_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configuration.g.dart';

@Riverpod(keepAlive: true)
Configuration getConfiguration(GetConfigurationRef ref) {
  const systemType = String.fromEnvironment('SystemType');
  switch (systemType) {
    case '3':
      return ref.read(cloverConfigurationProvider);
    case '4':
      return ref.read(webConfigurationProvider);
    case '6':
      return ref.read(paxConfigurationProvider);
    default:
      throw UnimplementedError();
  }
}

class Configuration {
  Configuration({
    required this.pages,
    required this.toastListOverlayPosition,
    required this.goRouter,
    required this.device,
    required this.services,
    required this.executionOnlyMode,
  });

  final PagesConfiguration pages;
  final Alignment toastListOverlayPosition;
  final Raw<GoRouter> goRouter;
  final ServiceConfiguration services;
  final DeviceConfiguration device;
  final ExecutionOnlyModeConfiguration
      executionOnlyMode; //order execution configuration
}

class PagesConfiguration {
  PagesConfiguration({
    required this.homePage,
    required this.ordersPage,
  });

  final Widget? homePage;
  final Widget? ordersPage;
}

class DeviceConfiguration {
  DeviceConfiguration({
    required this.systemType,
    required this.role,
    required this.dontNeedPasswordValidation,
    required this.dontNeedAdministrationFloatingActionButton,
    required this.dontNeedHomePageAuthentication,
    required this.needAdministrationAuthenticated,
    required this.hasTerminalId,
    required this.hasSerialNumber,
    required this.sendEmailAndSms,
    required this.sendEmailSupportDialog,
    required this.sendEmailOrderDetail,
    required this.printOrderDetail,
  });

  final int systemType;
  final int role;
  final bool dontNeedPasswordValidation;
  final bool dontNeedAdministrationFloatingActionButton;
  final bool dontNeedHomePageAuthentication;
  final bool needAdministrationAuthenticated;
  final bool hasTerminalId;
  final bool hasSerialNumber;
  final bool sendEmailAndSms;
  final bool sendEmailSupportDialog;
  final bool sendEmailOrderDetail;
  final bool printOrderDetail;
}

class ServiceConfiguration {
  ServiceConfiguration({
    required this.auth,
    required this.merchant,
    required this.mainProducts,
    required this.order,
  });

  final AuthInterface auth;
  final MerchantInterface merchant;
  final MainProductsInterface mainProducts;
  final OrderInterface order;
}

class ExecutionOnlyModeConfiguration {
  ExecutionOnlyModeConfiguration({
    required this.defaultValue,
  });
  final bool defaultValue;
}
