import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/screens/addresses_screen.dart';
import 'package:kids_mart/screens/profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _orderNotifications = true;
  bool _deliveryUpdates = true;

  void _showInfo(String title, String message) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const Text(
          'Manage your account, delivery preferences and support.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.notifications_outlined),
          title: const Text('Order notifications'),
          subtitle: const Text('Updates when an order is saved'),
          value: _orderNotifications,
          onChanged: (value) => setState(() => _orderNotifications = value),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.local_shipping_outlined),
          title: const Text('Delivery updates'),
          subtitle: const Text('Keep delivery status updates visible'),
          value: _deliveryUpdates,
          onChanged: (value) => setState(() => _deliveryUpdates = value),
        ),
        const Divider(),
        _link(Icons.person_outline_rounded, 'Profile', 'Manage your account details', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
        _link(Icons.location_on_outlined, 'Delivery addresses', 'Add, edit or choose an address', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressesScreen()))),
        const Divider(),
        const Padding(padding: EdgeInsets.only(top: 8, bottom: 4), child: Text('Support', style: TextStyle(fontWeight: FontWeight.w800))),
        _link(Icons.support_agent_outlined, 'Contact Us', 'Get help with an order', () => _showInfo('Contact Us', 'Keep your order number, item name and delivery phone number ready.')),
        _link(Icons.help_outline_rounded, 'Help Center', 'Shopping and checkout help', () => _showInfo('Help Center', 'Browse products, add them to Cart, then continue as a guest at checkout.')),
        _link(Icons.local_shipping_outlined, 'Shipping & Delivery', 'Delivery information', () => _showInfo('Shipping & Delivery', 'Delivery details are confirmed when an order is placed.')),
        _link(Icons.assignment_return_outlined, 'Returns & Refunds', 'Return policy information', () => _showInfo('Returns & Refunds', 'Keep your order number and item details before requesting help.')),
        _link(Icons.info_outline, 'About Us', 'Kids Mart information', () => _showInfo('About Us', 'Kids Mart brings learning, play and family essentials together.')),
      ],
    ),
  );

  Widget _link(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}
