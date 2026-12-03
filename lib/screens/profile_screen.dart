import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'my_items_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context) async {
    final name = TextEditingController(text: app.userName);
    final loc = TextEditingController(text: app.userLocation);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Edit profile'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 12),
          TextField(controller: loc, decoration: const InputDecoration(labelText: 'Location')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      app.userName = name.text.trim();
      app.userLocation = loc.text.trim().isEmpty ? app.userLocation : loc.text.trim();
      app.update();
      if (context.mounted) toast(context, 'Profile updated');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to use BorrowMate.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
    }
  }

  Widget _menu(IconData icon, String title, String? sub, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                Icon(icon, color: AppColors.darkTeal),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    if (sub != null) Text(sub, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ]),
            ),
          ),
        ),
      );

  Widget _stat(String n, String label, bool highlight) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: highlight ? AppColors.lightTeal : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: highlight ? AppColors.lightTeal : AppColors.border),
          ),
          child: Column(children: [
            Text(n, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.darkTeal)),
            Text(label, style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) => MaxWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
            Row(children: [
              const Text('Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const Spacer(),
              IconButton.outlined(
                onPressed: () => toast(context, 'Settings will be added in the next version.'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ]),
            const SizedBox(height: 12),
            Center(child: Avatar(image: 'assets/images/rabbi.jpg', name: app.userName, size: 100, ring: true)),
            const SizedBox(height: 12),
            Text(app.userName,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.location_on_outlined, size: 16, color: AppColors.teal),
              Text(app.userLocation, style: const TextStyle(color: AppColors.grey)),
            ]),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppColors.lightOrange, borderRadius: BorderRadius.circular(20)),
                child: Stars(app.userRating, reviews: app.userReviews),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              _stat('${app.itemsLent}', 'Items lent', true),
              const SizedBox(width: 12),
              _stat('${app.itemsBorrowed}', 'Items borrowed', false),
            ]),
            const SizedBox(height: 20),
            _menu(Icons.edit_outlined, 'Edit profile', null, () => _edit(context)),
            _menu(Icons.inventory_2_outlined, 'My items', 'Borrowed, lent, bought and sold',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyItemsScreen()))),
            _menu(Icons.settings_outlined, 'Settings', null,
                () => toast(context, 'Settings will be added in the next version.')),
            const SizedBox(height: 6),
            SizedBox(
              height: 50,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.lightRed,
                  foregroundColor: AppColors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
