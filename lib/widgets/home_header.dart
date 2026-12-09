import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/screens/notifications_screen.dart';
import 'package:kids_mart/screens/settings_screen.dart';
import 'package:kids_mart/screens/wishlist_screen.dart';
import 'package:kids_mart/widgets/brand_logo.dart';
import 'package:kids_mart/utils/auth_gate.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    this.trailingAction,
    this.showWishlist = false,
    this.horizontalPadding = 16,
  });

  final Widget? trailingAction;
  final bool showWishlist;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.maybeOf(context);
    final count = store?.unreadNotificationCount ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 16, horizontalPadding, 4),
      child: Row(
        children: [
          const Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: BrandLogo(),
            ),
          ),
          const SizedBox(width: 16),
          if (showWishlist) ...[
            IconButton(
              tooltip: 'Wishlist',
              onPressed: store == null
                  ? null
                  : () async {
                      if (!await requireSignIn(context) || !context.mounted) {
                        return;
                      }
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WishlistScreen(),
                        ),
                      );
                    },
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.favorite_border_rounded, color: ink),
            ),
            const SizedBox(width: 8),
          ],
          IconButton(
            tooltip: count == 0
                ? 'Notifications'
                : 'Notifications, $count unread',
            onPressed: store == null
                ? null
                : () async {
                    if (!await requireSignIn(context) || !context.mounted) {
                      return;
                    }
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              minimumSize: const Size(48, 48),
            ),
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text(count > 99 ? '99+' : '$count'),
              child: const Icon(Icons.notifications_none_rounded, color: ink),
            ),
          ),
          const SizedBox(width: 8),
          trailingAction ?? _moreMenu(context),
        ],
      ),
    );
  }

  Widget _moreMenu(BuildContext context) => PopupMenuButton<String>(
    icon: const Icon(Icons.more_horiz_rounded, color: ink),
    tooltip: 'More options',
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      minimumSize: const Size(48, 48),
    ),
    onSelected: (value) async {
      if (value == 'Logout') {
        final store = AppScope.maybeOf(context);
        if (store == null) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Log out?'),
            content: const Text('You can sign in again anytime.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Log out'),
              ),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        await store.signOut();
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('You have logged out')));
        }
        return;
      }
      if (!await requireSignIn(context) || !context.mounted) return;
      final page = switch (value) {
        'Wishlist' => const WishlistScreen(),
        _ => const SettingsScreen(),
      };
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    },
    itemBuilder: (context) => [
      const PopupMenuItem(
        value: 'Wishlist',
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.favorite_border_rounded),
          title: Text('Wishlist'),
        ),
      ),
      const PopupMenuItem(
        value: 'Settings',
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.settings_outlined),
          title: Text('Settings'),
        ),
      ),
      if (AppScope.maybeOf(context)?.isSignedIn == true)
        const PopupMenuItem(
          value: 'Logout',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout_rounded),
            title: Text('Logout'),
          ),
        ),
    ],
  );
}
