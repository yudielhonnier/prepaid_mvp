import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/local/dependencies.dart';
import 'package:prepaid/src/common/models/merchant.dart';
import 'package:prepaid/src/common/models/user_preferences.dart';
import 'package:prepaid/src/features/auth/domain/auth_models.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'preferences_provider.g.dart';

@riverpod
class PreferencesController extends _$PreferencesController {
  @override
  Future<UserPreferences> build() async {
    final repo = await ref.watch(preferencesLocalRepositoryProvider.future);
    var preferences = await repo.get();

    if (preferences == null) {
      // save default preferences
      preferences = UserPreferences(
        localization: 'en',
        themeMode: ThemeMode.system.index,
        textScale: 1,
      );
      await repo.save(preferences);
    }

    return preferences;
  }

  Future<void> setMode(ThemeMode mode) async {
    final repo = await ref.read(preferencesLocalRepositoryProvider.future);

    await update((state) async {
      final preferences = UserPreferences(
        localization: state.localization,
        textScale: state.textScale,
        themeMode: mode.index,
      );
      await repo.save(preferences);
      return state = preferences;
    });
  }

  Future<void> setLanguage(String language) async {
    final repo = await ref.read(preferencesLocalRepositoryProvider.future);

    await update((state) async {
      final preferences = UserPreferences(
        localization: language,
        themeMode: state.themeMode,
        textScale: state.textScale,
      );
      await repo.save(preferences);
      return preferences;
    });
  }

  Future<void> setTextScale(double scale) async {
    final repo = await ref.watch(preferencesLocalRepositoryProvider.future);

    await update((state) async {
      final preferences = UserPreferences(
        localization: state.localization,
        themeMode: state.themeMode,
        textScale: scale,
      );
      await repo.save(preferences);
      return preferences;
    });
  }
}

@riverpod
Future<GetSettingsResponseModel> getSettings(GetSettingsRef ref) async {
  final api = ref.read<BsApi>(apiProvider);
  final auth = await ref.read(authControllerProvider.future);
  final configuration = ref.watch(getConfigurationProvider);
  final response = await api.getSettings(
    request: GetSettingsModel(
      merchantId: auth.merchantId,
      merchantPassword: auth.merchantPassword,
      systemType: configuration.device.systemType,
    ),
  );
  return response;
}

@riverpod
class SettingsSave extends _$SettingsSave {
  @override
  bool build() {
    return false;
  }

  Future<void> save(
    SaveSettingsModel settings,
    void Function(ConfigurationModel) callBack,
  ) async {
    state = true;
    final api = ref.read(apiProvider);
    final auth = await ref.read(authControllerProvider.future);
    final configuration = ref.watch(getConfigurationProvider);
    try {
      final saved = await api.saveSettings(
        request: settings
          ..merchantId = auth.merchantId
          ..merchantPassword = auth.merchantPassword
          ..systemType = configuration.device.systemType,
      );
      await _updateMerchant(auth);
      callBack.call(saved.data!);
    } catch (_) {
    } finally {
      state = false;
    }
  }

  Future<void> _updateMerchant(AuthData auth) async {
    final merchantRepository =
        await ref.read(merchantLocalRepositoryProvider.future);
    final api = ref.read<BsApi>(apiProvider);
    final settings = await api.getSettings(
      request: GetSettingsModel(
        merchantId: auth.merchantId,
        merchantPassword: auth.merchantPassword,
      ),
    );
    await merchantRepository.save(
      Merchant(
        merchantId: auth.merchantId,
        canReleaseOrders: 1,
        tax: settings.data?.tax ?? 0,
        terminalId: -1,
      ),
    );
  }
}
