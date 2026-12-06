import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:my_samples/core/database/app_database.dart';
import 'package:my_samples/core/theme/theme_controller.dart';
import 'package:my_samples/features/feedback/data/models/feedback_item.dart';

/// Offline-first Feedback & Suggestions service.
///
/// Saves every user submission into the local SQLite `feedback` outbox first,
/// then posts it to a Google Sheet via Google Apps Script Web App.
/// If offline or unreachable, the item stays marked `'pending'` and retries
/// automatically on next app launch or resume.
class FeedbackService extends ChangeNotifier {
  static final FeedbackService _instance = FeedbackService._internal();
  factory FeedbackService() => _instance;
  FeedbackService._internal();

  /// Replace with your deployed Google Apps Script Web App URL
  /// (e.g. 'https://script.google.com/macros/s/AKfycb.../exec')
  static const String googleSheetWebhookUrl =
      'https://script.google.com/macros/s/AKfycbwvW1rLK-Q3-a4wHGbnrc5k38tMrnxqnSvgmZN191mkDhl4i_KjPuLVBCrdjsw6ZeCOWQ/exec';

  static const String appVersion = 'v0.1.0';

  final AppDatabase _db = AppDatabase();
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 8),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      // Google Apps Script Web Apps execute doPost and often reply with 302.
      validateStatus: (status) => status != null && status >= 200 && status < 400,
    ),
  );

  bool _isSyncing = false;
  int _pendingCount = 0;

  int get pendingCount => _pendingCount;

  /// True when a real Google Apps Script / HTTP endpoint URL has been configured.
  bool get isEndpointConfigured =>
      googleSheetWebhookUrl.startsWith('https://') ||
      googleSheetWebhookUrl.startsWith('http://');

  /// Optional override for unit tests to simulate online/offline responses.
  @visibleForTesting
  Future<bool> Function(FeedbackItem item)? remoteSenderOverride;

  @visibleForTesting
  void resetForTesting() {
    _isSyncing = false;
    _pendingCount = 0;
    remoteSenderOverride = null;
    notifyListeners();
  }

  /// Refresh the cached pending outbox count from SQLite.
  Future<int> refreshPendingCount() async {
    try {
      final pending = await _db.getPendingFeedback();
      _pendingCount = pending.length;
      notifyListeners();
      return _pendingCount;
    } catch (_) {
      return _pendingCount;
    }
  }

  /// Persist feedback locally in SQLite and attempt immediate Google Sheet delivery.
  /// Returns `true` if synced immediately, or `false` if queued offline as `'pending'`.
  Future<bool> submitFeedback({
    required String category,
    required int rating,
    required String message,
    String? contact,
  }) async {
    final now = DateTime.now();
    final trimmedContact = contact?.trim();
    final item = FeedbackItem(
      id: 'fb_${now.microsecondsSinceEpoch}',
      category: category,
      rating: rating.clamp(1, 5),
      message: message.trim(),
      contact: (trimmedContact == null || trimmedContact.isEmpty)
          ? null
          : trimmedContact,
      appVersion: appVersion,
      themeId: ThemeController().currentThemeId,
      platform: defaultTargetPlatform.name,
      syncStatus: 'pending',
      createdAt: now.toIso8601String(),
    );

    await _db.insertFeedback(item);
    await refreshPendingCount();

    final syncedCount = await syncPendingFeedback();
    return syncedCount > 0 && _pendingCount == 0;
  }

  /// Attempt to deliver all `'pending'` feedback items to Google Sheets.
  /// Returns the number of items successfully synced during this pass.
  Future<int> syncPendingFeedback() async {
    if (_isSyncing) return 0;
    if (!isEndpointConfigured && remoteSenderOverride == null) {
      await refreshPendingCount();
      return 0;
    }

    _isSyncing = true;
    int sentCount = 0;
    try {
      final pendingItems = await _db.getPendingFeedback();
      for (final item in pendingItems) {
        final success = await _sendToGoogleSheet(item);
        if (success) {
          await _db.markFeedbackSent(item.id);
          sentCount++;
        } else {
          // Stop early if network is still unavailable to preserve battery/order.
          break;
        }
      }
      await refreshPendingCount();
      return sentCount;
    } catch (e) {
      debugPrint('[FeedbackService] Sync error: $e');
      return sentCount;
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _sendToGoogleSheet(FeedbackItem item) async {
    if (remoteSenderOverride != null) {
      try {
        return await remoteSenderOverride!(item);
      } catch (_) {
        return false;
      }
    }

    try {
      final response = await _dio.post(
        googleSheetWebhookUrl,
        data: item.toPayloadJson(),
      );
      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 400;
    } catch (e) {
      debugPrint('[FeedbackService] Offline/failed sending ${item.id}: $e');
      return false;
    }
  }
}
