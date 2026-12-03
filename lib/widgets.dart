import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

/// Keeps content readable on tablets / wide screens.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.width = 600});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: width), child: child),
      );
}

class ItemImage extends StatelessWidget {
  const ItemImage(this.path, {super.key, this.radius = 12, this.fit = BoxFit.cover});
  final String? path;
  final double radius;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: path == null
          ? Container(
              color: AppColors.lightTeal,
              alignment: Alignment.center,
              child: const Icon(Icons.inventory_2_outlined, color: AppColors.teal, size: 32),
            )
          : Image.asset(path!, fit: fit, width: double.infinity, height: double.infinity),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.image, required this.name, this.size = 44, this.ring = false});
  final String? image;
  final String name;
  final double size;
  final bool ring;
  @override
  Widget build(BuildContext context) {
    final initials = name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0]).join();
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring ? 3 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring ? Border.all(color: AppColors.teal, width: 2) : null,
      ),
      child: ClipOval(
        child: image != null
            ? Image.asset(image!, fit: BoxFit.cover)
            : Container(
                color: AppColors.lightTeal,
                alignment: Alignment.center,
                child: Text(initials,
                    style: TextStyle(
                        color: AppColors.darkTeal, fontWeight: FontWeight.w600, fontSize: size * 0.36)),
              ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.bg = AppColors.lightTeal, this.fg = AppColors.darkTeal});
  final String text;
  final Color bg;
  final Color fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w600)),
      );
}

Tag typeTag(Item i) => i.forSale
    ? const Tag('Buy', bg: AppColors.lightOrange, fg: AppColors.orange)
    : const Tag('Borrow');

Widget statusTag(String status, DateTime end) {
  switch (status) {
    case 'Due':
      final days = end.difference(DateTime.now()).inDays + 1;
      return Tag('Due in $days day${days == 1 ? '' : 's'}', bg: AppColors.lightOrange, fg: AppColors.orange);
    case 'Active':
      return const Tag('Active');
    case 'Requested':
      return const Tag('Requested', bg: Color(0xFFF3F4F6), fg: AppColors.grey);
    case 'Paid':
      return const Tag('Paid');
    default:
      return const Tag('Returned', bg: Color(0xFFF3F4F6), fg: AppColors.grey);
  }
}

class Price extends StatelessWidget {
  const Price(this.item, {super.key, this.size = 15});
  final Item item;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
        item.priceLabel,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: item.forSale ? AppColors.orange : AppColors.darkTeal,
        ),
      );
}

class Stars extends StatelessWidget {
  const Stars(this.rating, {super.key, this.reviews});
  final double rating;
  final int? reviews;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
        const SizedBox(width: 2),
        Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        if (reviews != null)
          Text(' ($reviews reviews)', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
      ]);
}

/// Grid card used on the Home page.
class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key, required this.onTap});
  final Item item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                ItemImage(item.image, radius: 13),
                Positioned(left: 8, top: 8, child: typeTag(item)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 4),
                Row(children: [
                  Price(item, size: 14),
                  const Spacer(),
                  Text(item.mine ? 'Yours' : '${item.km} km',
                      style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// List row used on the Search page.
class ItemRow extends StatelessWidget {
  const ItemRow(this.item, {super.key, required this.onTap});
  final Item item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              SizedBox(width: 88, height: 88, child: ItemImage(item.image, radius: 10)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text(item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    ),
                    typeTag(item),
                  ]),
                  const SizedBox(height: 6),
                  Text(item.mine ? '${item.condition} · Your listing' : '${item.condition} · ${item.km} km away',
                      style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Price(item),
                    const Spacer(),
                    if (item.rating > 0) Stars(item.rating),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing, this.onTrailing});
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 12),
        child: Row(children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const Spacer(),
          if (trailing != null)
            GestureDetector(
              onTap: onTrailing,
              child: Text(trailing!,
                  style: const TextStyle(color: AppColors.darkTeal, fontSize: 13, fontWeight: FontWeight.w500)),
            ),
        ]),
      );
}

/// Small rounded "pill" tabs (Buy / Sell / Borrow / Lend etc.)
class PillTabs extends StatelessWidget {
  const PillTabs({super.key, required this.labels, required this.selected, required this.onChanged});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final sel = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: sel ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: sel
                      ? const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                      color: sel ? AppColors.darkTeal : AppColors.grey,
                    )),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Bottom-sheet single choice picker that returns the chosen option.
Future<String?> pickOption(BuildContext context, String title, List<String> options, String current) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ),
        ...options.map((o) => ListTile(
              title: Text(o),
              trailing: o == current ? const Icon(Icons.check_circle, color: AppColors.darkTeal) : null,
              onTap: () => Navigator.pop(ctx, o),
            )),
        const SizedBox(height: 8),
      ]),
    ),
  );
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

class BackCircle extends StatelessWidget {
  const BackCircle({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.maybePop(context),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.arrow_back, size: 20, color: AppColors.text),
            ),
          ),
        ),
      );
}
