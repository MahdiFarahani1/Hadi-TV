import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haditv/features/settings/domain/repositories/settings_repository.dart';
import 'package:haditv/features/settings/domain/usecases/get_languages_usecase.dart';
import 'package:haditv/features/settings/domain/usecases/get_settings_usecase.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final GetSettingsUseCase getSettingsUseCase;
  final GetLanguagesUseCase getLanguagesUseCase;
  final SettingsRepository settingsRepository;

  SettingsCubit({
    required this.getSettingsUseCase,
    required this.getLanguagesUseCase,
    required this.settingsRepository,
  }) : super(const SettingsInitial());

  String get languageCode => settingsRepository.getLanguageCode();
  String get themeMode => settingsRepository.getThemeMode();

  Future<void> loadSettings() async {
    emit(const SettingsLoading());

    final (settingsResult, langResult) = await (
      getSettingsUseCase(),
      getLanguagesUseCase(),
    ).wait;
    if (isClosed) return;

    // Both calls must succeed
    settingsResult.fold((failure) => emit(SettingsError(failure.message)), (
      settings,
    ) {
      langResult.fold((failure) => emit(SettingsError(failure.message)), (
        languages,
      ) {
        if (languages.isEmpty) {
          emit(const SettingsError('No languages returned from server.'));
          return;
        }

        emit(
          SettingsLoaded(
            settings: settings,
            languages: languages,
            selectedLanguageCode: languageCode,
            themeMode: themeMode,
          ),
        );
      });
    });
  }

  /// Persists the language choice and emits updated state.
  /// The Dio interceptor in [ApiClient] will pick it up on the next request.
  Future<void> changeLanguage(String abbr) async {
    if (state is! SettingsLoaded) return;

    await settingsRepository.saveLanguageCode(abbr);
    if (isClosed || languageCode != abbr || state is! SettingsLoaded) return;
    emit((state as SettingsLoaded).copyWith(selectedLanguageCode: abbr));

    final settingsResult = await getSettingsUseCase();
    if (isClosed || languageCode != abbr || state is! SettingsLoaded) return;
    settingsResult.fold(
      (_) {},
      (settings) =>
          emit((state as SettingsLoaded).copyWith(settings: settings)),
    );
  }

  Future<void> changeTheme(String mode) async {
    if (state is! SettingsLoaded) return;
    await settingsRepository.saveThemeMode(mode);
    if (isClosed || themeMode != mode || state is! SettingsLoaded) return;
    emit((state as SettingsLoaded).copyWith(themeMode: mode));
  }

  Future<void> clearAllCache() => settingsRepository.clearCache();
}
