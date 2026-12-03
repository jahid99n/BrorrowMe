import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'payment_screen.dart';

class BorrowRequestScreen extends StatefulWidget {
  const BorrowRequestScreen({super.key, required this.item});
  final Item item;
  @override
  State<BorrowRequestScreen> createState() => _BorrowRequestScreenState();
}

class _BorrowRequestScreenState extends State<BorrowRequestScreen> {
  static const deposit = 25.0;
  late DateTime _start;
  late DateTime _end;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _start = DateTime(n.year, n.month, n.day).add(const Duration(days: 1));
    _end = _start.add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  int get _days => _end.difference(_start).inDays + 1;
  double get _cost => _days * widget.item.price;
  double get _total => _cost + deposit;

  Future<void> _pickDates() async {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final range = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
      initialDateRange: DateTimeRange(start: _start, end: _end),
      helpText: 'Select borrow dates',
      saveText: 'Done',
    );
    if (range != null) {
      setState(() {
        _start = range.start;
        _end = range.end;
      });
    }
  }

  Widget _row(String l, String r, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(l,
              style: TextStyle(
                  color: bold ? AppColors.text : AppColors.grey,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                  fontSize: bold ? 16 : 14)),
          const Spacer(),
          Text(r,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  color: bold ? AppColors.darkTeal : AppColors.text,
                  fontSize: bold ? 17 : 14)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(leading: const BackCircle(), title: const Text('Borrow request')),
      body: MaxWidth(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              SizedBox(width: 70, height: 70, child: ItemImage(item.image, radius: 10)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  Text('Owner: ${item.ownerName}', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                  const SizedBox(height: 4),
                  Price(item),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Select dates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickDates,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lightTeal,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.teal),
              ),
              child: Row(children: [
                const Icon(Icons.calendar_month, color: AppColors.darkTeal),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Start: ${fmtDay(_start)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text('Return by: ${fmtDay(_end)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                  ]),
                ),
                const Text('Change', style: TextStyle(color: AppColors.darkTeal, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              _row('$_days day${_days == 1 ? '' : 's'} × \$${item.price.toStringAsFixed(0)}/day',
                  '\$${_cost.toStringAsFixed(2)}'),
              _row('Refundable deposit', '\$${deposit.toStringAsFixed(2)}'),
              const Divider(height: 20),
              _row('Total', '\$${_total.toStringAsFixed(2)}', bold: true),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Note to owner', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Let ${item.ownerName.split(' ').first} know when you\'re picking it up...',
            ),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentScreen(item: item, start: _start, end: _end, total: _total),
              ),
            ),
            child: const Text('Send request'),
          ),
        ),
      ),
    );
  }
}
