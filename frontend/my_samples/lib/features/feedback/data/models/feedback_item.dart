/// Represents a user-submitted feedback or feature suggestion stored in
/// the local SQLite outbox until synced to Google Sheets.
class FeedbackItem {
  final String id;
  final String category;
  final int rating;
  final String message;
  final String? contact;
  final String appVersion;
  final String themeId;
  final String platform;
  final String syncStatus; // 'pending' | 'sent'
  final String createdAt;

  const FeedbackItem({
    required this.id,
    required this.category,
    required this.rating,
    required this.message,
    this.contact,
    required this.appVersion,
    required this.themeId,
    required this.platform,
    this.syncStatus = 'pending',
    required this.createdAt,
  });

  bool get isPending => syncStatus == 'pending';

  Map<String, dynamic> toPayloadJson() {
    return {
      'id': id,
      'category': category,
      'rating': rating,
      'message': message,
      'contact': contact ?? '',
      'appVersion': appVersion,
      'themeId': themeId,
      'platform': platform,
      'createdAt': createdAt,
    };
  }

  factory FeedbackItem.fromRow(Map<String, dynamic> row) {
    return FeedbackItem(
      id: row['id'] as String,
      category: row['category'] as String? ?? 'Other',
      rating: (row['rating'] as num?)?.toInt() ?? 5,
      message: row['message'] as String? ?? '',
      contact: row['contact'] as String?,
      appVersion: row['app_version'] as String? ?? 'v0.1.0',
      themeId: row['theme_id'] as String? ?? 'deep_marine',
      platform: row['platform'] as String? ?? 'android',
      syncStatus: row['sync_status'] as String? ?? 'pending',
      createdAt: row['created_at'] as String? ?? '',
    );
  }
}
