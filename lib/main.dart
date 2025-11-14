import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/app.dart';
import 'package:prepaid/src/common/logging/logger.dart';
import 'package:prepaid/src/common/utils/contants.dart';
import 'package:responsive_builder/responsive_builder.dart';
// ignore: depend_on_referenced_packages
import 'package:stack_trace/stack_trace.dart' as stack_trace;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // This line fix this https://stackoverflow.com/a/73770713/11150947
  FlutterError.demangleStackTrace = (StackTrace stack) {
    if (stack is stack_trace.Trace) return stack.vmTrace;
    if (stack is stack_trace.Chain) return stack.toTrace().vmTrace;
    return stack;
  };

  ResponsiveSizingConfig.instance.setCustomBreakpoints(
    const ScreenBreakpoints(desktop: 800, tablet: 500, watch: 200),
  );

  logger = await buildLogger();
  FlutterError.onError = (details) {
    logger?.e(details.exceptionAsString(), stackTrace: details.stack);
  };

  runApp(
    ProviderScope(
      child: RootRestorationScope(
        restorationId: 'root',
        child: DevicePreview(
          // ignore: avoid_redundant_argument_values
          enabled: kDebugMode && DevEnvConf.showDevicePreview,
          builder: (context) => const App(),
        ),
      ),
    ),
  );
}
