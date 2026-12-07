import 'package:flutter/material.dart';

/// App-specific colors that aren't part of the standard [ColorScheme].
/// Access via `context.appColors` (defined in `context_extension.dart`).
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.homeBlue,
    required this.onHomeBlue,
    required this.homeProgress,
    required this.homeTrack,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.info,
    required this.onInfo,
    this.successContainer,
    this.onSuccessContainer,
    this.warningContainer,
    this.onWarningContainer,
    this.infoContainer,
    this.onInfoContainer,
  });

  final Color homeBlue, onHomeBlue, homeProgress, homeTrack;
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color info;
  final Color onInfo;
  final Color? successContainer;
  final Color? onSuccessContainer;
  final Color? warningContainer;
  final Color? onWarningContainer;
  final Color? infoContainer;
  final Color? onInfoContainer;

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? homeBlue,
    Color? onHomeBlue,
    Color? homeProgress,
    Color? homeTrack,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? info,
    Color? onInfo,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return AppColorsExtension(
      homeBlue: homeBlue ?? this.homeBlue,
      onHomeBlue: onHomeBlue ?? this.onHomeBlue,
      homeProgress: homeProgress ?? this.homeProgress,
      homeTrack: homeTrack ?? this.homeTrack,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      homeBlue: Color.lerp(homeBlue, other.homeBlue, t)!,
      onHomeBlue: Color.lerp(onHomeBlue, other.onHomeBlue, t)!,
      homeProgress: Color.lerp(homeProgress, other.homeProgress, t)!,
      homeTrack: Color.lerp(homeTrack, other.homeTrack, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t),
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t),
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t),
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t),
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t),
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t),
    );
  }
}

/// Helper class to define the actual color palettes
class AppPalettes {
  AppPalettes._();

  // homeBlue / homeTrack follow the HODOR hero card (see hodor_theme.dart).
  static const light = AppColorsExtension(
    homeBlue: Color(0xFF0A33F0),
    onHomeBlue: Colors.white,
    homeProgress: Color(0xFF00B4FF),
    homeTrack: Color(0xFFD6E4FF),
    success: Color(0xFF2E7D32),
    onSuccess: Colors.white,
    successContainer: Color(0xFFA5D6A7),
    onSuccessContainer: Color(0xFF1B5E20),
    warning: Color(0xFFED6C02),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFFCC80),
    onWarningContainer: Color(0xFFE65100),
    info: Color(0xFF0288D1),
    onInfo: Colors.white,
    infoContainer: Color(0xFF81D4FA),
    onInfoContainer: Color(0xFF01579B),
  );

  static const dark = AppColorsExtension(
    homeBlue: Color(0xFF0B2BC4),
    onHomeBlue: Colors.white,
    homeProgress: Color(0xFF00D8FF),
    homeTrack: Color(0xFF16307A),
    success: Color(0xFF8ED5AC),
    onSuccess: Color(0xFF102D1E),
    successContainer: Color(0xFF1B3B2C),
    onSuccessContainer: Color(0xFFC3F0D5),
    warning: Color(0xFFE9C078),
    onWarning: Color(0xFF30230D),
    warningContainer: Color(0xFF43351F),
    onWarningContainer: Color(0xFFF7DDA8),
    info: Color(0xFF9CCAFF),
    onInfo: Color(0xFF102D48),
    infoContainer: Color(0xFF24394D),
    onInfoContainer: Color(0xFFD7E9FF),
  );
}

/// Access semantic colors via `context.appColors` from `context_extension.dart`.
/// Example: `context.appColors.success`
