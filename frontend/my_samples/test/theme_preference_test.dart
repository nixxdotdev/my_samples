import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_samples/core/constants/app_colors.dart';
import 'package:my_samples/core/database/app_database.dart';
import 'package:my_samples/core/notifications/local_notification_service.dart';
import 'package:my_samples/core/storage/local_storage_service.dart';
import 'package:my_samples/core/theme/app_color_palette.dart';
import 'package:my_samples/core/theme/theme_controller.dart';
import 'package:my_samples/core/widgets/brand_logo.dart';
import 'package:my_samples/features/about/presentation/widgets/theme_preference_card.dart';
import 'package:my_samples/features/samples/data/api/sample_api.dart';
import 'package:my_samples/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('ThemeController & About ThemePreferenceCard Suite', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await LocalStorageService().clearAll();
      ThemeController().resetForTesting();
      LocalNotificationService().enableMockMode();
      AppDatabase().setCustomFactory(databaseFactoryFfi, path: inMemoryDatabasePath);
      await AppDatabase().clearAll();
      SampleApi().resetForTesting();
    });

    tearDown(() async {
      await AppDatabase().close();
    });

    test('Defaults to Deep Marine and persists user-selected theme', () async {
      final controller = ThemeController();
      await controller.init();

      expect(controller.currentThemeId, AppColorPalette.deepMarine.id);
      expect(AppColors.primary, AppColorPalette.deepMarine.primary);

      await controller.setTheme(AppColorPalette.creatorRose.id);
      expect(controller.currentThemeId, AppColorPalette.creatorRose.id);
      expect(AppColors.primary, AppColorPalette.creatorRose.primary);
      expect(AppColors.background, AppColorPalette.creatorRose.background);

      // Simulate fresh app restart
      controller.resetForTesting();
      await controller.init();
      expect(controller.currentThemeId, AppColorPalette.creatorRose.id);
      expect(AppColors.primary, AppColorPalette.creatorRose.primary);
    });

    testWidgets('ThemePreferenceCard lets user switch color theme on About page', (
      WidgetTester tester,
    ) async {
      await ThemeController().init();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: ThemePreferenceCard(),
              ),
            ),
          ),
        ),
      );

      expect(find.text('App Color Theme'), findsOneWidget);
      for (final palette in AppColorPalette.presets) {
        expect(find.text(palette.name), findsOneWidget);
      }

      // Tap Midnight Dark theme card
      await tester.tap(find.text('Midnight Dark'));
      await tester.pumpAndSettle();

      expect(ThemeController().currentThemeId, AppColorPalette.midnightDark.id);
      expect(AppColors.background, AppColorPalette.midnightDark.background);
    });

    testWidgets(
      'Switching theme on About tab updates Scaffold, BottomNav, and AboutScreen instantly',
      (WidgetTester tester) async {
        await tester.runAsync(() async {
          await ThemeController().init();
          await SampleApi().init();
        });

        await tester.pumpWidget(const MySampleApp());
        await tester.pumpAndSettle();

        // Navigate to About tab
        await tester.tap(find.text('About'));
        await tester.pumpAndSettle();

        // Confirm initial Scaffold background is Deep Marine
        Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, AppColorPalette.deepMarine.background);

        // Scroll to and tap Midnight Dark
        final midnightTile = find.text('Midnight Dark');
        await tester.ensureVisible(midnightTile);
        await tester.tap(midnightTile);
        await tester.pumpAndSettle();

        // Entire Scaffold, AboutScreen text, and BottomNav update instantly while staying on About
        scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(
          scaffold.backgroundColor,
          AppColorPalette.midnightDark.background,
        );
        final aboutHeading = tester.widget<Text>(find.text('About MySample'));
        expect(
          aboutHeading.style?.color,
          AppColorPalette.midnightDark.textPrimary,
        );
        final bottomNavLabel = tester.widget<Text>(find.text('About'));
        expect(
          bottomNavLabel.style?.color,
          AppColorPalette.midnightDark.primary,
        );

        // BrandLogo badge gradient also updates to Midnight Dark immediately
        final brandLogoContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(BrandLogo),
                matching: find.byType(Container),
              )
              .first,
        );
        final decoration = brandLogoContainer.decoration as BoxDecoration;
        final gradient = decoration.gradient as LinearGradient;
        expect(gradient.colors, AppColorPalette.midnightDark.analyticsGradient);
      },
    );
  });
}
