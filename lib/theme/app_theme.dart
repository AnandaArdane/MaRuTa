// Hand-written: maps the generated tokens (app_tokens.dart) onto Material 3.
// Mockup is light-only and completely flat (no shadows), so elevation and
// surface tint are switched off everywhere.

import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      // Coral = main call to action (Lanjut, Simpan, FAB +). Text on it is always dark.
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      primaryContainer: AppColors.accentSoft,
      onPrimaryContainer: AppColors.onAccentSoft,
      // Forest = selected state, dark hero cards, "Rutin" tag.
      secondary: AppColors.selected,
      onSecondary: AppColors.onSelected,
      // M3 NavigationBar indicator uses secondaryContainer: sage-100 like the mockup.
      secondaryContainer: AppColors.surfaceMuted,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppPalette.forest700,
      onTertiary: AppPalette.white,
      error: AppColors.dangerText,
      onError: AppPalette.white,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceMuted,
      surfaceContainerHigh: AppColors.surfaceMuted,
      surfaceContainerHighest: AppColors.divider,
      outline: AppColors.divider,
      outlineVariant: AppColors.border,
      inverseSurface: AppColors.toastBg,
      onInverseSurface: AppColors.toastFg,
      inversePrimary: AppColors.toastAction,
      shadow: Colors.transparent,
      scrim: Color(0x66000000),
    );

    final textTheme = TextTheme(
      displayLarge: AppTypography.displayXl,
      displayMedium: AppTypography.display,
      displaySmall: AppTypography.headline,
      headlineMedium: AppTypography.number,
      headlineSmall: AppTypography.stepperValue,
      titleLarge: AppTypography.subheadline,
      titleMedium: AppTypography.title,
      titleSmall: AppTypography.optionLabel,
      bodyLarge: AppTypography.bodyStrong,
      bodyMedium: AppTypography.body,
      bodySmall: AppTypography.caption,
      labelLarge: AppTypography.labelStrong,
      labelMedium: AppTypography.chip,
      labelSmall: AppTypography.tag,
    ).apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary);

    const pill56 = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxxl)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: kFontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded, // 44+ touch targets

      // Primary button: coral, 56 tall, fully rounded (Lanjut / Simpan / Kembali ke Beranda).
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: AppColors.surfaceMuted,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: pill56,
          textStyle: AppTypography.button,
          elevation: AppElevation.none,
        ),
      ),
      // Secondary button: sage-100 fill ("Tambah lagi", tombol kembali bulat).
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.surfaceMuted,
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: pill56,
          textStyle: AppTypography.button.copyWith(fontWeight: FontWeight.w700),
          elevation: AppElevation.none,
          shadowColor: Colors.transparent,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(AppSize.touchTarget, AppSize.touchTarget),
          textStyle: AppTypography.labelStrong,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: AppColors.surfaceMuted,
          foregroundColor: AppColors.textPrimary,
          disabledForegroundColor: AppColors.iconDisabled,
          fixedSize: const Size(AppSize.iconButton, AppSize.iconButton),
          iconSize: AppSize.iconMd,
          shape: const CircleBorder(),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        elevation: AppElevation.none,
        focusElevation: AppElevation.none,
        hoverElevation: AppElevation.none,
        highlightElevation: AppElevation.none,
        shape: CircleBorder(),
        sizeConstraints: BoxConstraints.tightFor(width: AppSize.fab, height: AppSize.fab),
        iconSize: AppSize.iconLg,
      ),

      // Text field: sage-100 pill, 56 tall, no outline.
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.s20, vertical: 18),
        hintStyle: TextStyle(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxxl)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxxl)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.selected, width: AppBorder.emphasis),
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxxl)),
        ),
      ),

      // Standard card: sage-100, radius 24, flat.
      cardTheme: const CardThemeData(
        color: AppColors.surfaceMuted,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: AppElevation.none,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxl)),
        ),
      ),

      // Chips / tags: pill. Colours per tag come from AppColors.tag*.
      chipTheme: const ChipThemeData(
        shape: StadiumBorder(),
        side: BorderSide.none,
        labelStyle: AppTypography.chip,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s10, vertical: AppSpace.s4),
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.selected,
        secondaryLabelStyle: TextStyle(color: AppColors.onSelected),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: AppBorder.hairline,
        space: AppBorder.hairline,
      ),

      // Toast with "Urungkan": ink, radius 20, coral action.
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.toastBg,
        contentTextStyle: TextStyle(
          fontFamily: kFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.toastFg,
        ),
        actionTextColor: AppColors.toastAction,
        elevation: AppElevation.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      ),

      // Bottom nav: white, 88 tall, sage-100 pill indicator.
      // Note: M3 draws the indicator at 64x32; for the exact 48x28 pill and the
      // centre coral "+" button, build a small custom bar using AppSize.nav*.
      navigationBarTheme: NavigationBarThemeData(
        height: AppSize.bottomNavHeight,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
        indicatorColor: AppColors.surfaceMuted,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => AppTypography.navLabel.copyWith(
            color: s.contains(WidgetState.selected)
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: AppSize.iconMd,
            color: s.contains(WidgetState.selected)
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: kFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.selected,
        linearTrackColor: AppColors.surface,
        linearMinHeight: AppSize.progressBar,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.xxxl)),
        ),
      ),
    );
  }
}
