import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/analytics/analytics_service.dart';
import '../core/di/dependency_injection.dart';
import '../core/localization/generated/app_localizations.dart';
import '../core/routing/app_router.dart';
import '../core/routing/navigator_key.dart';
import '../core/routing/routes.dart';
import '../design_system/tokens/pernit_colors.dart';
import '../design_system/tokens/pernit_font_weights.dart';
import '../design_system/tokens/pernit_text_theme.dart';

class PernitApp extends StatelessWidget {
  const PernitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: false,
      splitScreenMode: true,
      builder: (context, child) {
        final textTheme = PernitTextTheme.build();

        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          navigatorObservers: [sl<AnalyticsService>().getObserver()],
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: PernitTextTheme.cairoFontFamily,
            textTheme: textTheme,
            colorScheme: ColorScheme.fromSeed(
              seedColor: PernitColors.primary,
              brightness: Brightness.light,
              primary: PernitColors.primary,
              onPrimary: PernitColors.textInverse,
              surface: PernitColors.surface,
              onSurface: PernitColors.textStrong,
              outlineVariant: PernitColors.borderMuted,
              error: PernitColors.danger,
            ),
            chipTheme: ChipThemeData(
              backgroundColor: PernitColors.surface,
              selectedColor: PernitColors.primarySurface,
              secondarySelectedColor: PernitColors.primarySurface,
              checkmarkColor: PernitColors.primary,
              labelStyle: textTheme.labelMedium?.copyWith(
                color: PernitColors.textStrong,
              ),
              secondaryLabelStyle: textTheme.labelMedium?.copyWith(
                color: PernitColors.primaryDark,
              ),
              side: const BorderSide(color: PernitColors.borderMuted),
              shape: const StadiumBorder(),
            ),
            tabBarTheme: TabBarThemeData(
              labelColor: PernitColors.primaryDark,
              unselectedLabelColor: PernitColors.textMuted,
              indicatorColor: PernitColors.primary,
              dividerColor: PernitColors.borderMuted,
              labelStyle: textTheme.labelLarge,
              unselectedLabelStyle: textTheme.labelLarge,
            ),
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              color: PernitColors.primary,
              linearTrackColor: PernitColors.primarySurface,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: PernitColors.primary,
                textStyle: textTheme.labelLarge,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            dividerTheme: const DividerThemeData(
              color: PernitColors.borderMuted,
              thickness: 1,
              space: 1,
            ),
            cardTheme: const CardThemeData(
              color: PernitColors.surface,
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: PernitColors.borderMuted),
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
            listTileTheme: ListTileThemeData(
              titleTextStyle: textTheme.titleSmall?.copyWith(
                color: PernitColors.primaryDark,
              ),
              subtitleTextStyle: textTheme.bodySmall?.copyWith(
                color: PernitColors.textMuted,
                height: 1.55,
              ),
              iconColor: PernitColors.textMuted,
              horizontalTitleGap: 12,
            ),
            bottomSheetTheme: const BottomSheetThemeData(
              backgroundColor: PernitColors.surface,
              surfaceTintColor: PernitColors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: PernitColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                textStyle: textTheme.labelLarge,
                minimumSize: const Size(64, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                textStyle: textTheme.labelLarge,
                minimumSize: const Size(64, 48),
                side: const BorderSide(color: PernitColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            expansionTileTheme: const ExpansionTileThemeData(
              shape: Border(),
              collapsedShape: Border(),
              iconColor: PernitColors.primary,
              collapsedIconColor: PernitColors.textMuted,
            ),
            scaffoldBackgroundColor: PernitColors.background,
            appBarTheme: AppBarTheme(
              centerTitle: false,
              shape: const Border(
                bottom: BorderSide(color: PernitColors.borderMuted),
              ),
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: PernitColors.surface,
              foregroundColor: PernitColors.textStrong,
              surfaceTintColor: PernitColors.surface,
              titleTextStyle: textTheme.titleLarge?.copyWith(
                color: PernitColors.textStrong,
                fontWeight: PernitFontWeights.bold,
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              prefixIconColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.error)
                    ? PernitColors.danger
                    : states.contains(WidgetState.focused)
                    ? PernitColors.primary
                    : PernitColors.textMuted,
              ),
              floatingLabelStyle: textTheme.bodyMedium?.copyWith(
                color: PernitColors.primary,
              ),
              errorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: PernitColors.danger),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: PernitColors.danger, width: 2),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              errorMaxLines: 3,
              errorStyle: textTheme.bodySmall?.copyWith(
                color: PernitColors.danger,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              fillColor: PernitColors.surface,
              labelStyle: textTheme.bodyMedium?.copyWith(
                color: PernitColors.textMuted,
              ),
              hintStyle: textTheme.bodyMedium?.copyWith(
                color: PernitColors.textMuted,
              ),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: PernitColors.border),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: PernitColors.primary, width: 2),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              height: 70.h,
              backgroundColor: PernitColors.surface,
              surfaceTintColor: PernitColors.surface,
              indicatorColor: PernitColors.primary.withValues(alpha: 0.12),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return textTheme.labelSmall?.copyWith(
                  color: selected
                      ? PernitColors.primary
                      : PernitColors.textMuted,
                  fontWeight: PernitFontWeights.bold,
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: selected
                      ? PernitColors.primary
                      : PernitColors.textMuted,
                  size: 22.r,
                );
              }),
            ),
          ),
          localeListResolutionCallback: (locales, supported) =>
              basicLocaleListResolution(locales, const [
                Locale('ar'),
                Locale('en'),
              ]),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          initialRoute: Routes.startup,
          onGenerateRoute: sl<AppRouter>().onGenerateRoute,
          builder: (context, materialChild) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.noScaling),
              child: materialChild!,
            );
          },
        );
      },
    );
  }
}
