import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_samples/core/database/app_database.dart';
import 'package:my_samples/core/notifications/local_notification_service.dart';
import 'package:my_samples/core/storage/local_storage_service.dart';
import 'package:my_samples/core/theme/theme_controller.dart';
import 'package:my_samples/features/feedback/data/models/feedback_item.dart';
import 'package:my_samples/features/feedback/data/services/feedback_service.dart';
import 'package:my_samples/features/feedback/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:my_samples/features/navigation/presentation/screens/main_navigation_screen.dart';
import 'package:my_samples/features/samples/data/api/sample_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Feedback Outbox & Google Sheet Sync Suite', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await LocalStorageService().clearAll();
      ThemeController().resetForTesting();
      await ThemeController().init();
      AppDatabase().setCustomFactory(
        databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      await AppDatabase().clearAll();
      LocalNotificationService().enableMockMode();
      SampleApi().resetForTesting();
      FeedbackService().resetForTesting();
    });

    tearDown(() async {
      await AppDatabase().close();
    });

    test(
      'Queues feedback as pending when offline and auto-syncs on retry when online',
      () async {
        final service = FeedbackService();
        bool isOnline = false;
        final delivered = <FeedbackItem>[];

        service.remoteSenderOverride = (item) async {
          if (!isOnline) return false;
          delivered.add(item);
          return true;
        };

        // 1. User submits while offline
        final sentNow = await service.submitFeedback(
          category: 'Feature Idea',
          rating: 5,
          message: 'Please add CSV export for my monthly samples!',
          contact: '@creator_ph',
        );

        expect(sentNow, isFalse);
        expect(service.pendingCount, 1);

        final dbItems = await AppDatabase().getAllFeedback();
        expect(dbItems.length, 1);
        expect(dbItems.first.syncStatus, 'pending');
        expect(dbItems.first.category, 'Feature Idea');
        expect(dbItems.first.rating, 5);

        // 2. Network returns -> app launches/resumes and triggers syncPendingFeedback()
        isOnline = true;
        final syncedCount = await service.syncPendingFeedback();

        expect(syncedCount, 1);
        expect(service.pendingCount, 0);
        expect(delivered.length, 1);
        expect(
          delivered.first.message,
          'Please add CSV export for my monthly samples!',
        );

        final updatedRows = await AppDatabase().getAllFeedback();
        expect(updatedRows.first.syncStatus, 'sent');

        // 3. Re-running sync does not duplicate already-sent items
        final secondSync = await service.syncPendingFeedback();
        expect(secondSync, 0);
        expect(delivered.length, 1);
      },
    );

    testWidgets(
      'FeedbackBottomSheet saves offline entry and shows offline confirmation',
      (WidgetTester tester) async {
        final service = FeedbackService();
        service.remoteSenderOverride = (_) async => false; // Simulate offline

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => FeedbackBottomSheet.show(context),
                  child: const Text('Open Feedback'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Feedback'));
        await tester.pumpAndSettle();

        expect(find.text('Feedback & Suggestions'), findsOneWidget);

        // Pick Bug Report chip & enter message
        await tester.tap(find.text('Bug Report'));
        await tester.enterText(
          find.byType(TextFormField).first,
          'Dark mode looks crisp, please add sample edit too.',
        );

        final submitBtn = find.text('Submit Feedback');
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();

        await tester.runAsync(() async {
          await tester.tap(submitBtn);
          // Wait deterministically for SQLite insert + sync attempt to complete
          final deadline = DateTime.now().add(const Duration(seconds: 3));
          while (service.pendingCount == 0 &&
              DateTime.now().isBefore(deadline)) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        });
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          find.text(
            'Saved offline! It will send automatically when you are online.',
          ),
          findsOneWidget,
        );
        expect(service.pendingCount, 1);
      },
    );

    testWidgets(
      'Shows FeedbackBottomSheet once when user presses Back to exit on first session',
      (WidgetTester tester) async {
        await tester.runAsync(() async {
          await SampleApi().init();
        });

        await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
        await tester.pumpAndSettle();

        expect(LocalStorageService().hasShownExitFeedbackPrompt(), isFalse);

        // First Back press on root screen triggers feedback prompt instead of exiting
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.text('Feedback & Suggestions'), findsOneWidget);
        expect(
          find.text('Before you go — how is MySample so far?'),
          findsOneWidget,
        );
        expect(find.text('Skip & Exit App'), findsOneWidget);
        expect(LocalStorageService().hasShownExitFeedbackPrompt(), isTrue);
      },
    );

    testWidgets(
      'Shows FeedbackBottomSheet once after user leaves first session via background and resumes',
      (WidgetTester tester) async {
        await tester.runAsync(() async {
          await SampleApi().init();
        });

        await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
        await tester.pumpAndSettle();

        void transitionToBackground() {
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        }

        void transitionToForeground() {
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        }

        // Simulate leaving app (Home swipe / background)
        transitionToBackground();
        await tester.pump();
        expect(LocalStorageService().hasLeftFirstSession(), isTrue);

        // Simulate returning / re-opening app
        await tester.runAsync(() async {
          transitionToForeground();
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();

        expect(find.text('Feedback & Suggestions'), findsOneWidget);
        expect(LocalStorageService().hasShownExitFeedbackPrompt(), isTrue);

        // Dismiss sheet and verify a second pause/resume does NOT re-open it
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Feedback & Suggestions'), findsNothing);

        transitionToBackground();
        await tester.pump();
        await tester.runAsync(() async {
          transitionToForeground();
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();
        expect(find.text('Feedback & Suggestions'), findsNothing);
      },
    );
  });
}
