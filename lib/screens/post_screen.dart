import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});
  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  int _type = 0; // 0 Lend, 1 Sell
  String _category = 'Camping';
  String _condition = 'Like New';
  String? _photo;
  DateTimeRange? _dates;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final p = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Choose a photo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: sampleImages
                  .map((s) => GestureDetector(onTap: () => Navigator.pop(ctx, s), child: ItemImage(s, radius: 10)))
                  .toList(),
            ),
          ]),
        ),
      ),
    );
    if (p != null) setState(() => _photo = p);
  }

  Future<void> _pickDates() async {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final r = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 180)),
      initialDateRange: _dates ?? DateTimeRange(start: today, end: today.add(const Duration(days: 14))),
    );
    if (r != null) setState(() => _dates = r);
  }

  void _post() {
    if (!_form.currentState!.validate()) return;
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final dates = _dates ?? DateTimeRange(start: today, end: today.add(const Duration(days: 14)));
    app.addItem(Item(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      category: _category,
      condition: _condition,
      price: double.parse(_price.text.trim()),
      forSale: _type == 1,
      ownerName: app.userName,
      km: 0,
      location: app.userLocation,
      description: _desc.text.trim().isEmpty ? 'No description added.' : _desc.text.trim(),
      from: dates.start,
      to: dates.end,
      image: _photo,
      mine: true,
    ));
    toast(context, 'Your item "${_title.text.trim()}" is now live!');
    _form.currentState!.reset();
    _title.clear();
    _desc.clear();
    _price.clear();
    setState(() {
      _photo = null;
      _dates = null;
    });
    FocusScope.of(context).unfocus();
    app.goTab(0);
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w500)),
      );

  Widget _select(String value, List<String> options, String title, ValueChanged<String> onPick) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final v = await pickOption(context, title, options, value);
        if (v != null) onPick(v);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Expanded(child: Text(value)),
          const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaxWidth(
        child: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
            Row(children: [
              const Text('Post a listing', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const Spacer(),
              TextButton(onPressed: () => app.goTab(0), child: const Text('Close')),
            ]),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pickPhoto,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.lightTeal,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.teal),
                ),
                child: _photo != null
                    ? Stack(fit: StackFit.expand, children: [
                        ItemImage(_photo, radius: 15),
                        const Positioned(right: 8, top: 8, child: Tag('Tap to change', bg: Colors.white)),
                      ])
                    : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.darkTeal, size: 32),
                        SizedBox(height: 8),
                        Text('Add photos', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.darkTeal)),
                        Text('Add a clear photo of your item', style: TextStyle(color: AppColors.grey, fontSize: 12)),
                      ]),
              ),
            ),
            _label('Listing type'),
            PillTabs(labels: const ['Lend', 'Sell'], selected: _type, onChanged: (i) => setState(() => _type = i)),
            _label('Title'),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(hintText: 'e.g. 4-Person Camping Tent'),
              validator: (v) => (v == null || v.trim().length < 3) ? 'Please enter a title' : null,
            ),
            _label('Description'),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Share dimensions, included accessories, and pickup notes...'),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Category'),
                  _select(_category, categories, 'Category', (v) => setState(() => _category = v)),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Condition'),
                  _select(_condition, conditions, 'Condition', (v) => setState(() => _condition = v)),
                ]),
              ),
            ]),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label(_type == 0 ? 'Price (\$/day)' : 'Price (\$)'),
                  TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: '15', prefixText: '\$ '),
                    validator: (v) {
                      final p = double.tryParse(v?.trim() ?? '');
                      return (p == null || p <= 0) ? 'Enter a price' : null;
                    },
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _label('Available dates'),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDates,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        _dates == null ? 'Select dates' : '${fmtDate(_dates!.start)} – ${fmtDate(_dates!.end)}',
                        style: TextStyle(color: _dates == null ? AppColors.grey : AppColors.text),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _post, child: const Text('Post item')),
          ]),
        ),
      ),
    );
  }
}
