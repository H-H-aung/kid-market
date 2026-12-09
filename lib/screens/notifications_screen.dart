import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/screens/orders_screen.dart';
import 'package:kids_mart/widgets/empty_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markNotificationsReadOnOpen();
    });
  }

  Future<void> _markNotificationsReadOnOpen() async {
    if (!mounted) return;
    final store = AppScope.of(context);
    if (store.unreadNotificationCount == 0 || _saving) return;

    setState(() => _saving = true);
    await saveAction(context, store.markAllNotificationsRead);
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _open(AppNotification item) async {
    if (_saving) return;
    final store = AppScope.of(context);
    setState(() => _saving = true);
    final ok =
        store.isNotificationRead(item.id) ||
        await saveAction(context, () => store.markNotificationRead(item.id));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrdersScreen(orderId: item.orderId)),
      );
    }
  }

  Future<void> _markAllRead(AppStore store) async {
    if (_saving || store.unreadNotificationCount == 0) return;
    setState(() => _saving = true);
    await saveAction(context, store.markAllNotificationsRead);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final unread = store.unreadNotificationCount;
    final items = store.notifications
        .where((item) => !_unreadOnly || !store.isNotificationRead(item.id))
        .toList();

    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: _saving || unread == 0
                ? null
                : () => _markAllRead(store),
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NotificationSummary(unread: unread),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        _unreadOnly ? 'Unread updates' : 'All updates',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: unread == 0 || _saving
                            ? null
                            : () => _markAllRead(store),
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: const Text('Read all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: !_unreadOnly,
                        onSelected: (_) => setState(() => _unreadOnly = false),
                      ),
                      ChoiceChip(
                        label: Text('Unread ($unread)'),
                        selected: _unreadOnly,
                        onSelected: (_) => setState(() => _unreadOnly = true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 80),
                child: EmptyState(
                  Icons.notifications_none_rounded,
                  _unreadOnly
                      ? 'No unread notifications'
                      : 'No notifications yet',
                  _unreadOnly
                      ? 'You have read all your updates.'
                      : 'Order updates will appear here.',
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _NotificationCard(
                  item: items[index],
                  isRead: store.isNotificationRead(items[index].id),
                  disabled: _saving,
                  onTap: () => _open(items[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationSummary extends StatelessWidget {
  const _NotificationSummary({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final caughtUp = unread == 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: caughtUp
              ? const [Color(0xFFEAF9F4), Color(0xFFF5FCFA)]
              : const [Color(0xFFE6F2FF), Color(0xFFF5F9FF)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: caughtUp ? const Color(0xFFD4F3E8) : Colors.white,
            ),
            child: Icon(
              caughtUp
                  ? Icons.mark_email_read_outlined
                  : Icons.notifications_active_outlined,
              color: caughtUp ? const Color(0xFF159B72) : blue,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caughtUp
                      ? "You're all caught up"
                      : '$unread unread ${unread == 1 ? 'notification' : 'notifications'}',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  caughtUp
                      ? 'We will let you know when there is an update.'
                      : 'Tap an update to see its order details.',
                  style: const TextStyle(
                    color: muted,
                    height: 1.35,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.isRead,
    required this.disabled,
    required this.onTap,
  });

  final AppNotification item;
  final bool isRead;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final localDate = item.createdAt.toLocal();
    final date = localizations.formatMediumDate(localDate);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localDate),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return Semantics(
      label: isRead ? 'Read notification' : 'Unread notification',
      button: true,
      child: Material(
        color: isRead ? Colors.white : const Color(0xFFF0F7FF),
        elevation: isRead ? 0 : 1,
        shadowColor: const Color(0x1A1688F8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: isRead ? const Color(0xFFE8EEF5) : const Color(0xFFBEDDFF),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isRead
                        ? const Color(0xFFF0F4F9)
                        : const Color(0xFFD9EBFF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(Icons.receipt_long_outlined, color: blue),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                color: ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(
                                color: blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.message,
                        style: const TextStyle(
                          color: muted,
                          height: 1.45,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 11),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            '$date • $time',
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                          const Text(
                            'View order',
                            style: TextStyle(
                              color: blue,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
