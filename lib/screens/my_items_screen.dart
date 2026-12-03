import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'item_details_screen.dart';

class MyItemsScreen extends StatefulWidget {
  const MyItemsScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  State<MyItemsScreen> createState() => _MyItemsScreenState();
}

class _MyItemsScreenState extends State<MyItemsScreen> {
  static const _tabs = ['Borrowed', 'Lent', 'Bought', 'Sold'];
  late int _tab = widget.initialTab;

  Future<void> _confirmReturn(Txn t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Confirm return?'),
        content: Text('Confirm that you returned the ${t.item.title} to ${t.otherUser}. '
            'Your \$25 deposit will be released.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    app.confirmReturn(t);
    _showRating(t);
  }

  void _showRating(Txn t) {
    int stars = 5;
    final comment = TextEditingController();
    final owner = t.otherUser ?? t.item.ownerName;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Avatar(image: t.item.ownerAvatar, name: owner, size: 64, ring: true),
            const SizedBox(height: 10),
            Text('Rate $owner', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            Text('How was borrowing the ${t.item.title}?', style: const TextStyle(color: AppColors.grey)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  iconSize: 40,
                  onPressed: () => setSheet(() => stars = i + 1),
                  icon: Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: AppColors.orange),
                );
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: comment,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Share how pickup, condition, and communication went...'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                app.rate(t);
                Navigator.pop(ctx);
                toast(context, 'Thanks! You rated $owner $stars star${stars == 1 ? '' : 's'}.');
              },
              child: const Text('Submit rating'),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _card(Txn t) {
    final canReturn = t.type == 'Borrowed' && (t.status == 'Active' || t.status == 'Due');
    final canRate = t.status == 'Returned' && !t.rated;
    final sub = switch (t.type) {
      'Borrowed' => 'From ${t.otherUser} · ${fmtDate(t.start)} – ${fmtDate(t.end)}',
      'Lent' => 'To ${t.otherUser} · ${fmtDate(t.start)} – ${fmtDate(t.end)}',
      'Bought' => 'From ${t.otherUser} · \$${t.total.toStringAsFixed(0)}',
      _ => 'To ${t.otherUser} · \$${t.total.toStringAsFixed(0)}',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: t.item))),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              Row(children: [
                SizedBox(width: 64, height: 64, child: ItemImage(t.item.image, radius: 10)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(t.item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      ),
                      statusTag(t.status, t.end),
                    ]),
                    const SizedBox(height: 4),
                    Text(sub, style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                  ]),
                ),
              ]),
              if (canReturn) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(onPressed: () => _confirmReturn(t), child: const Text('Confirm return')),
                ),
              ],
              if (canRate) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _showRating(t),
                    icon: const Icon(Icons.star_outline_rounded, color: AppColors.orange),
                    label: const Text('Rate owner'),
                  ),
                ),
              ],
              if (t.status == 'Requested') ...[
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.hourglass_top, size: 16, color: AppColors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('Waiting for ${t.otherUser?.split(' ').first} to accept',
                        style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                  ),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackCircle(), title: const Text('My items')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.txns.where((t) => t.type == _tabs[_tab]).toList();
          return MaxWidth(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: PillTabs(labels: _tabs, selected: _tab, onChanged: (i) => setState(() => _tab = i)),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.inventory_2_outlined, size: 52, color: AppColors.teal),
                          const SizedBox(height: 10),
                          Text('No ${_tabs[_tab].toLowerCase()} items yet',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ]),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: list.map(_card).toList(),
                      ),
              ),
            ]),
          );
        },
      ),
    );
  }
}
