import 'dart:developer';

import 'package:go_router/go_router.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

// TODO: Check if this is the correct way to use riverpod

@Riverpod(keepAlive: true)
Raw<GoRouter> router(RouterRef ref) {
  final configuration = ref.watch(getConfigurationProvider);
  return configuration.goRouter;
}

@Riverpod(keepAlive: true)
Raw<GoRouter> routerClover(RouterCloverRef ref) {
  return GoRouter(
    redirect: (context, state) {
      //print route
      log('Go ${state.fullPath}');
      return null;
    },
    initialLocation: const HomeRoute().location,
    navigatorKey: rootNavigatorKey,
    routes: $appRoutes,
  );
}

@Riverpod(keepAlive: true)
Raw<GoRouter> routerWeb(RouterWebRef ref) {
  return GoRouter(
    redirect: (context, state) async {
      log('Go ${state.fullPath}');
      // Obtener el estado de autenticación
      final auth = await ref.read(authControllerProvider.future);
      final unauthenticated = auth.isUnauthenticated;
      // Si el usuario no está autenticado
      final loginLocation = const LoginRoute().location;
      if (unauthenticated && state.fullPath?.contains(loginLocation) == false) {
        return loginLocation;
      }

      // No se necesita redirección
      return null;
    },
    initialLocation: const HomeRoute().location,
    navigatorKey: rootNavigatorKey,
    routes: $appRoutes,
  );
}

@Riverpod(keepAlive: true)
Raw<GoRouter> routerPax(RouterPaxRef ref) {
  return GoRouter(
    redirect: (context, state) async {
      log('Go ${state.fullPath}');
      // Obtener el estado de autenticación
      final auth = await ref.read(authControllerProvider.future);
      final unauthenticated = auth.isUnauthenticated;
      // Si el usuario no está autenticado
      final loginLocation = const LoginRoute().location;
      if (unauthenticated && state.fullPath?.contains(loginLocation) == false) {
        return loginLocation;
      }
      final ordersLocation = const HomeRoute().location;
      final notFound = const NotFoundRoute().location;
      if (state.fullPath?.contains(loginLocation) == false &&
          state.fullPath?.contains(ordersLocation) == false) {
        return notFound;
      }

      // No se necesita redirección
      return null;
    },
    initialLocation: const HomeRoute().location,
    navigatorKey: rootNavigatorKey,
    routes: $appRoutes,
  );
}
