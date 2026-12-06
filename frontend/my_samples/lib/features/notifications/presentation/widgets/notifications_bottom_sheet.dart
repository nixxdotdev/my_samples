import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:my_samples/core/constants/app_colors.dart';
import 'package:my_samples/core/notifications/local_notification_service.dart';
import 'package:my_samples/features/notifications/presentation/widgets/notification_card.dart';
import 'package:my_samples/features/samples/data/api/sample_api.dart';

class NotificationsBottomSheet extends StatefulWidget {
  final VoidCallback? onUpdated;

  const NotificationsBottomSheet({super.key, this.onUpdated});

  static void show(BuildContext context, {VoidCallback? onUpdated}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NotificationsBottomSheet(onUpdated: onUpdated),
    );
  }

  @override
  State<NotificationsBottomSheet> createState() =>
      _NotificationsBottomSheetState();
}

class _NotificationsBottomSheetState extends State<NotificationsBottomSheet> {
  bool? _osNotificationsEnabled;
  bool? _exactAlarmsEnabled;

  @override
  void initState() {
    super.initState();
    _loadNotificationStatus();
  }

  Future<void> _loadNotificationStatus() async {
    final service = LocalNotificationService();
    final enabled = await service.areNotificationsEnabled();
    final exact = await service.canScheduleExactNotifications();
    if (!mounted) return;
    setState(() {
      _osNotificationsEnabled = enabled;
      _exactAlarmsEnabled = exact;
    });
  }

  Widget _buildDeviceStatusBanner() {
    if (_osNotificationsEnabled == null) return const SizedBox.shrink();

    final isEnabled = _osNotificationsEnabled!;
    final exactOk = _exactAlarmsEnabled ?? true;

    // [DISABLED FOR DEPLOYMENT] Hide banner when alerts are enabled;
    // only show actionable warning if device OS permissions are blocked.
    if (isEnabled && exactOk) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isEnabled
            ? AppColors.surfaceMuted.withValues(alpha: 0.7)
            : AppColors.critical.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEnabled
              ? AppColors.border
              : AppColors.critical.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isEnabled ? LucideIcons.bellRing : LucideIcons.bellOff,
                size: 16,
                color: isEnabled ? AppColors.primary : AppColors.critical,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isEnabled
                      ? 'Alerts enabled (Alarms & reminders restricted)'
                      : 'Device notifications are disabled',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isEnabled ? AppColors.textPrimary : AppColors.critical,
                  ),
                ),
              ),
              if (!isEnabled)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () async {
                    final granted =
                        await LocalNotificationService().requestPermissions();
                    if (granted) {
                      await SampleApi().checkDeadlines();
                      widget.onUpdated?.call();
                    }
                    await _loadNotificationStatus();
                  },
                  child: Text(
                    'Enable',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.critical,
                    ),
                  ),
                ),
              // [DISABLED FOR DEPLOYMENT] Manual test alert button
              // else
              //   TextButton(
              //     style: TextButton.styleFrom(
              //       padding: const EdgeInsets.symmetric(horizontal: 8),
              //       minimumSize: const Size(0, 28),
              //       tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              //     ),
              //     onPressed: () async {
              //       final ok =
              //           await LocalNotificationService().sendTestNotification();
              //       if (!mounted) return;
              //       ScaffoldMessenger.of(context).showSnackBar(
              //         SnackBar(
              //           content: Text(
              //             ok
              //                 ? 'Test alert sent! Check your status bar.'
              //                 : 'Enable notifications in phone Settings first.',
              //           ),
              //           behavior: SnackBarBehavior.floating,
              //         ),
              //       );
              //     },
              //     child: Text(
              //       'Test Alert',
              //       style: GoogleFonts.dmSans(
              //         fontSize: 12,
              //         fontWeight: FontWeight.w700,
              //         color: AppColors.primary,
              //       ),
              //     ),
              //   ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'On Xiaomi/HyperOS: enable Notifications, Floating notifications, and set Battery saver to "No restrictions" in App Info.',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = SampleApi().getNotifications();
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4.5,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),

          // Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Notifications',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (unreadCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.critical,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$unreadCount new',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (unreadCount > 0)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        SampleApi().markAllNotificationsAsRead();
                      });
                      widget.onUpdated?.call();
                    },
                    child: Text(
                      'Mark all as read',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColors.border),

          _buildDeviceStatusBanner(),

          // Notifications List
          Expanded(
            child: notifications.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.bellOff,
                            size: 40,
                            color: AppColors.textMuted.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No notifications yet',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: notifications.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      return NotificationCard(
                        item: item,
                        onTap: () {
                          setState(() {
                            SampleApi().markNotificationAsRead(item.id);
                          });
                          widget.onUpdated?.call();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
