import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import '../constants/app_text.dart';
import '../data/providers.dart';
import '../models/catalog/app_notification.dart';
import '../widgets/catalog/screen_header.dart';

/// Screen 28 - Notifications feed (Today / Yesterday / dated groups).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static String _groupLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(d.year, d.month, d.day)).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${_months[d.month - 1]} ${d.day}, ${d.year}';
  }

  static IconData _icon(String type) {
    switch (type) {
      case 'payment':
      case 'card':
        return Icons.account_balance_wallet_outlined;
      case 'offer':
        return Icons.local_activity_outlined;
      case 'account':
        return Icons.person_outline;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Notifications'),
              Expanded(
                child: async.when(
                  loading: () =>
                  const Center(child: CircularProgressIndicator()),
                  error: (_, __) =>
                  const Center(child: Text('Something went wrong')),
                  data: (items) {
                    if (items.isEmpty) {
                      return const Center(child: Text('No notifications yet'));
                    }
                    final groups = <String, List<AppNotification>>{};
                    for (final n in items) {
                      groups
                          .putIfAbsent(_groupLabel(n.createdAt), () => [])
                          .add(n);
                    }
                    return ListView(
                      children: [
                        for (final e in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 14),
                            child: Text(e.key,
                                style: AppText.heading.copyWith(fontSize: 18)),
                          ),
                          for (final n in e.value)
                            _NotificationTile(
                              item: n,
                              onTap: () {
                                final uid = ref.read(uidProvider);
                                if (uid != null && !n.isRead) {
                                  ref
                                      .read(catalogRepoProvider)
                                      .markNotificationRead(uid, n.id);
                                }
                              },
                            ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});
  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.softBlueBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: unread ? AppColors.primary : Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: AppColors.dark.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3)),
                ],
              ),
              child: Icon(NotificationsScreen._icon(item.type),
                  color: unread ? Colors.white : AppColors.dark),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading.copyWith(fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(item.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.bodyGrey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}