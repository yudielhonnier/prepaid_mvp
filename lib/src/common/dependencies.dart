// ignore_for_file: avoid_dynamic_calls

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/logging/logger.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:prepaid/src/common/utils/package_info_service.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dependencies.g.dart';

@Riverpod(keepAlive: true)
BsApi api(ApiRef ref) {
  final configuration = ref.watch(getConfigurationProvider);
  final packageInfoFuture = ref.watch(getPackageInfoProvider.future);

  final dio = Dio()
    ..interceptors.addAll(
      [
        CheckResponseInterceptor(),
        PrettyDioLogger(
          logPrint: (l) => logger?.i(l.toString()),
          compact: false,
          requestBody: true,
        ),
        PlatformAndSoftwareVersionInterceptor(
          device: configuration.device,
          packageInfoFuture: packageInfoFuture,
        ),
      ],
    );
  return BsApi(
    dio,
    baseUrl: DevEnvConf.useLocalProxy ? DevCorsApi.bsUrl : BsApi.defaultUrl,
  );
}

@Riverpod(keepAlive: true)
PrepaidUpdateApi updateApi(UpdateApiRef ref) {
  final configuration = ref.watch(getConfigurationProvider);
  final packageInfoFuture = ref.watch(getPackageInfoProvider.future);

  final dio = Dio()
    ..interceptors.addAll(
      [
        CheckResponseInterceptor(),
        PrettyDioLogger(
          logPrint: (l) => logger?.i(l.toString()),
          compact: false,
          requestBody: true,
          requestHeader: true,
          maxWidth: 2000,
        ),
        PlatformAndSoftwareVersionInterceptor(
          device: configuration.device,
          packageInfoFuture: packageInfoFuture,
        ),
      ],
    );
  return PrepaidUpdateApi(
    dio,
    baseUrl: DevEnvConf.useLocalProxy
        ? DevCorsApi.updateUrl
        : PrepaidUpdateApi.defaultUrl,
  );
}

@Riverpod(keepAlive: true)
IdentityApi identityApi(IdentityApiRef ref) {
  final dio = Dio(
    BaseOptions(
      contentType: 'application/x-www-form-urlencoded6',
    ),
  )..interceptors.addAll(
      [
        PrettyDioLogger(
          logPrint: (l) => logger?.i(l.toString()),
          compact: false,
          requestBody: true,
          requestHeader: true,
        ),
      ],
    );
  return IdentityApi(
    dio,
    baseUrl: DevEnvConf.useLocalProxy
        ? DevCorsApi.identityUrl
        : IdentityApi.defaultUrl,
  );
}

@Riverpod(keepAlive: true)
BlackstoneApi blackstoneApi(BlackstoneApiRef ref) {
  final configuration = ref.watch(getConfigurationProvider);
  final packageInfoFuture = ref.watch(getPackageInfoProvider.future);
  final dio = Dio()
    ..interceptors.addAll(
      [
        CheckResponseInterceptor(),
        PrettyDioLogger(
          logPrint: (l) => logger?.i(l.toString()),
          compact: false,
          requestBody: true,
          requestHeader: true,
        ),
        PlatformAndSoftwareVersionInterceptor(
          device: configuration.device,
          packageInfoFuture: packageInfoFuture,
        ),
      ],
    );
  return BlackstoneApi(
    dio,
    baseUrl: DevEnvConf.useLocalProxy
        ? DevCorsApi.blackstoneUrl
        : BlackstoneApi.defaultUrl,
  );
}

class CheckResponseInterceptor extends Interceptor {
  CheckResponseInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!(options.headers.containsKey('Content-Type') &&
        options.headers['Content-Type'] != null &&
        options.headers['Content-Type']
            .toString()
            .contains('application/x-www-form-urlencoded'))) {
      options.headers['Content-type'] = 'application/json';
      options.headers['Accept'] = 'application/json';
    }
    super.onRequest(options, handler);
  }
}

class CheckErrorResponseInterceptor extends Interceptor {
  CheckErrorResponseInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Content-type'] = 'application/json';
    options.headers['Accept'] = 'application/json';
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    try {
      if (response.data['Status'] != 200) {
        handler.reject(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            message: response.data['message'] as String?,
            type: DioExceptionType.badResponse,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    } finally {
      super.onResponse(response, handler);
    }
  }
}

class DevCorsApi {
  static const String blackstoneUrl = 'http://localhost:3000/blackstoneapi/';
  static const String bsUrl = 'http://localhost:3000/bsapi/';
  static const String identityUrl = 'http://localhost:3000/identityapi/';
  static const String updateUrl = 'http://localhost:3000/updateapi/';
}

class PlatformAndSoftwareVersionInterceptor extends Interceptor {
  PlatformAndSoftwareVersionInterceptor({
    required this.device,
    required this.packageInfoFuture,
  });
  DeviceConfiguration device;
  Future<PackageInfo> packageInfoFuture;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final systemType = device.systemType;
    final softwareVersion =
        await packageInfoFuture.then((value) => value.version);

    if (kDebugMode) {
      print(options.data.runtimeType);
    }
    try {
      if (options.method == 'POST') {
        var isPascalCase = true;

        try {
          isPascalCase = RegExp('[A-Z]')
                  .matchAsPrefix(options.data.keys.first.toString()) !=
              null;
        } catch (e) {
          isPascalCase = true;
        }

        if (isPascalCase) {
          options.data['SystemType'] = systemType;
          options.data['SoftwareVersion'] = softwareVersion;
        } else {
          options.data['systemType'] = systemType;
          options.data['softwareVersion'] = softwareVersion;
        }
      } else {
        options.queryParameters['systemType'] = systemType;
        options.queryParameters['softwareVersion'] = softwareVersion;
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }

    super.onRequest(options, handler);
  }
}
