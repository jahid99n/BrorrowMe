import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'borrow_request_screen.dart';
import 'chat_screen.dart';
import 'payment_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  const ItemDetailsScreen({super.key, required this.item});
  final Item item;
  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  bool _saved = false;

  Widget _info(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppColors.darkTeal, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 14.5)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        leading: const BackCircle(),
        title: const Text('Item details', style: TextStyle(fontSize: 17)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_saved ? Icons.favorite : Icons.favorite_border,
                color: _saved ? AppColors.red : AppColors.text),
            onPressed: () {
              setState(() => _saved = !_saved);
              toast(context, _saved ? 'Saved to favourites' : 'Removed from favourites');
            },
          ),
        ],
      ),
      body: MaxWidth(
        child: ListView(children: [
          AspectRatio(
            aspectRatio: 390 / 246,
            child: Stack(fit: StackFit.expand, children: [
              ItemImage(item.image, radius: 0),
              Positioned(
                left: 16,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text(item.forSale ? 'For sale' : 'Available to borrow',
                      style: const TextStyle(
                          color: AppColors.darkTeal, fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(item.forSale ? item.priceLabel : '${item.priceLabel} to borrow',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: item.forSale ? AppColors.orange : AppColors.darkTeal)),
              const SizedBox(height: 8),
              Text(item.description, style: const TextStyle(color: AppColors.grey)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                  color: AppColors.bg,
                ),
                child: Column(children: [
                  _info(Icons.verified_outlined, 'Condition', item.condition),
                  if (!item.forSale)
                    _info(Icons.calendar_month_outlined, 'Available dates',
                        '${fmtDate(item.from)} – ${fmtDate(item.to)}'),
                  _info(Icons.location_on_outlined, 'Location',
                      item.mine ? item.location : '${item.location} · ${item.km} km away'),
                ]),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  Avatar(
                      image: item.mine ? 'assets/images/rabbi.jpg' : item.ownerAvatar,
                      name: item.ownerName,
                      size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.mine ? 'You' : item.ownerName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      if (item.rating > 0) Stars(item.rating, reviews: item.reviews),
                    ]),
                  ),
                  const Icon(Icons.verified, color: AppColors.teal),
                ]),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: item.mine
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
                child: Row(children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        app.openChat(item.ownerName, item.ownerAvatar, item);
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => ChatScreen(owner: item.ownerName)));
                      },
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: const Text('Chat', maxLines: 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => item.forSale
                              ? PaymentScreen(item: item)
                              : BorrowRequestScreen(item: item),
                        ),
                      ),
                      child: FittedBox(child: Text(item.forSale ? 'Buy now' : 'Request to borrow', maxLines: 1)),
                    ),
                  ),
                ]),
              ),
            ),
    );
  }
}
