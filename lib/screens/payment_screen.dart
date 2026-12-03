import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'my_items_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.item, this.start, this.end, this.total});
  final Item item;
  final DateTime? start;
  final DateTime? end;
  final double? total;
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _method = 0;
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);

  static const _methods = [
    (Icons.credit_card, 'Card', 'Visa ending in 4821'),
    (Icons.account_balance_wallet_outlined, 'PayPal', 'rabbi@borrowmate.app'),
    (Icons.payments_outlined, 'Cash on pickup', 'Pay the owner in person'),
  ];

  bool get _buy => widget.item.forSale;
  DateTime get _pickupDay => widget.start ?? DateTime.now().add(const Duration(days: 1));
  double get _total => widget.total ?? widget.item.price;

  String _timeLabel() {
    final s = DateTime(2000, 1, 1, _time.hour, _time.minute);
    final e = s.add(const Duration(hours: 1));
    return '${fmtDay(_pickupDay)} · ${fmtTime(s)} – ${fmtTime(e)}';
  }

  void _confirm() {
    final item = widget.item;
    final t = Txn(
      item: item,
      type: _buy ? 'Bought' : 'Borrowed',
      status: _buy ? 'Paid' : 'Requested',
      start: widget.start ?? DateTime.now(),
      end: widget.end ?? DateTime.now(),
      total: _total,
      otherUser: item.ownerName,
    );
    app.addTxn(t);
    final first = item.ownerName.split(' ').first;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: AppColors.lightTeal, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle, color: AppColors.darkTeal, size: 40),
            ),
            const SizedBox(height: 16),
            Text(_buy ? 'Order placed!' : 'Request sent!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              _buy
                  ? 'Payment done. $first will meet you for pickup.'
                  : 'Waiting for $first to accept. We\'ll notify you when $first replies.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.schedule, size: 18, color: AppColors.darkTeal),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_timeLabel(), style: const TextStyle(fontSize: 13))),
                ]),
                const SizedBox(height: 6),
                const Row(children: [
                  Icon(Icons.location_on_outlined, size: 18, color: AppColors.orange),
                  SizedBox(width: 8),
                  Text('Maple St & 4th Ave', style: TextStyle(fontSize: 13)),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final nav = Navigator.of(context);
                Navigator.of(ctx).pop();
                nav.popUntil((r) => r.isFirst);
                nav.push(MaterialPageRoute(
                    builder: (_) => MyItemsScreen(initialTab: _buy ? 2 : 0)));
              },
              child: const Text('View my items'),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackCircle(), title: const Text('Payment & pickup')),
      body: MaxWidth(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Payment method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          ...List.generate(_methods.length, (i) {
            final m = _methods[i];
            final sel = i == _method;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _method = i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.lightTeal : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel ? AppColors.teal : AppColors.border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(children: [
                    Icon(m.$1, color: AppColors.darkTeal),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(m.$3, style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                      ]),
                    ),
                    Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: sel ? AppColors.darkTeal : AppColors.grey),
                  ]),
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          const Text('Pickup location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              const SizedBox(height: 150, child: ItemImage('assets/images/map.jpg', radius: 13)),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  const Icon(Icons.location_on_outlined, color: AppColors.orange),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Maple St & 4th Ave')),
                  Text(widget.item.km == 0 ? '' : '${widget.item.km} km',
                      style: const TextStyle(color: AppColors.grey)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Pickup time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              final t = await showTimePicker(context: context, initialTime: _time);
              if (t != null) setState(() => _time = t);
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                const Icon(Icons.schedule, color: AppColors.darkTeal),
                const SizedBox(width: 10),
                Expanded(child: Text(_timeLabel())),
                const Text('Edit', style: TextStyle(color: AppColors.darkTeal, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Text(_buy ? 'Total due' : 'Total due (incl. \$25 deposit)',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('\$${_total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.darkTeal)),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(onPressed: _confirm, child: const Text('Confirm')),
        ),
      ),
    );
  }
}
