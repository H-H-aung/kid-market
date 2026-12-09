import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/data/app_store.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});
  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  Future<void> _edit([SavedAddress? address]) async {
    final name = TextEditingController(text: address?.recipient);
    final phone = TextEditingController(text: address?.phone);
    final location = TextEditingController(text: address?.address);
    final city = TextEditingController(text: address?.city ?? 'Yangon');
    final formKey = GlobalKey<FormState>();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(address == null ? 'Add address' : 'Edit address', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 16),
            TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Recipient name'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a name' : null),
            const SizedBox(height: 10),
            TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone number', hintText: '09 123 456 789'), validator: (v) => !isValidPhone(v ?? '') ? 'Enter a valid phone number' : null),
            const SizedBox(height: 10),
            TextFormField(controller: location, minLines: 2, maxLines: 3, decoration: const InputDecoration(labelText: 'Delivery address'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter an address' : null),
            const SizedBox(height: 10),
            TextFormField(controller: city, decoration: const InputDecoration(labelText: 'City'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a city' : null),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () async { if (!formKey.currentState!.validate()) return; try { await AppScope.of(context).saveAddress(SavedAddress(id: address?.id ?? DateTime.now().microsecondsSinceEpoch.toString(), recipient: name.text.trim(), phone: phone.text.trim(), address: location.text.trim(), city: city.text.trim())); if (sheetContext.mounted) Navigator.pop(sheetContext, true); } catch (_) { if (sheetContext.mounted) ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('Could not save address. Please try again.'))); } }, child: const Text('Save address'))),
          ]),
          ),
        ),
      ),
    );
    // The bottom-sheet route may still be animating after showModalBottomSheet
    // completes. Disposing these controllers here can make TextFormField use a
    // disposed controller during that final animation frame.
    if (saved == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(title: const Text('Delivery addresses'), backgroundColor: canvas),
      floatingActionButton: FloatingActionButton.extended(onPressed: _edit, icon: const Icon(Icons.add), label: const Text('Add address')),
      body: store.addresses.isEmpty
          ? const Center(child: Text('Add a delivery address for checkout.', style: TextStyle(color: muted)))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: store.addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) { final address = store.addresses[index]; final isDefault = store.defaultAddress?.id == address.id; return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Icon(Icons.location_on_outlined, color: blue), const SizedBox(width: 8), Expanded(child: Text(address.recipient, style: const TextStyle(fontWeight: FontWeight.w800))), if (isDefault) const Chip(label: Text('Default address'))]), const SizedBox(height: 8), Text('${address.phone}\n${address.address}', style: const TextStyle(height: 1.45)), const SizedBox(height: 8), Row(children: [TextButton(onPressed: () => _edit(address), child: const Text('Edit')), if (!isDefault) TextButton(onPressed: () async { await store.setDefaultAddress(address.id); if (mounted) setState(() {}); }, child: const Text('Set default')), TextButton(onPressed: () async { final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Delete address?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))])); if (confirmed == true) { await store.removeAddress(address.id); if (mounted) setState(() {}); } }, child: const Text('Delete'))])]))); },
            ),
    );
  }
}
