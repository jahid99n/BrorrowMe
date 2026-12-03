import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'item_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final items = app.items;
          return LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth > 700 ? 4 : (c.maxWidth > 500 ? 3 : 2);
            return CustomScrollView(slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      GestureDetector(
                        onTap: () => app.goTab(4),
                        child: Avatar(image: 'assets/images/rabbi.jpg', name: app.userName, size: 44),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Hi, ${app.userName.split(' ').first}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          Row(children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: AppColors.teal),
                            const SizedBox(width: 2),
                            Text(app.userLocation,
                                style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                          ]),
                        ]),
                      ),
                      IconButton.outlined(
                        onPressed: () => toast(context, 'No new notifications'),
                        icon: const Icon(Icons.notifications_none),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    // Search bar opens the Search tab
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => app.goTab(1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(children: [
                          Icon(Icons.search, color: AppColors.grey),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text('Search drills, tents, bikes nearby...',
                                style: TextStyle(color: AppColors.grey)),
                          ),
                          Icon(Icons.tune, color: AppColors.darkTeal),
                        ]),
                      ),
                    ),
                    SectionTitle('Categories', trailing: 'See all', onTrailing: () {
                      app.category = 'All';
                      app.goTab(1);
                    }),
                    GridView.count(
                      crossAxisCount: cols == 2 ? 3 : 6,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.55,
                      children: categories.map((cat) {
                        final first = cat == 'Tools';
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => app.setCategoryAndSearch(cat),
                          child: Container(
                            decoration: BoxDecoration(
                              color: first ? AppColors.lightTeal : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: first ? AppColors.teal : AppColors.border),
                            ),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(categoryIcons[cat], color: AppColors.darkTeal),
                              const SizedBox(height: 4),
                              Text(cat, style: const TextStyle(fontSize: 12)),
                            ]),
                          ),
                        );
                      }).toList(),
                    ),
                    const SectionTitle('Nearby items', trailing: 'Within 3 km'),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => ItemCard(
                      items[i],
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: items[i]))),
                    ),
                    childCount: items.length,
                  ),
                ),
              ),
            ]);
          });
        },
      ),
    );
  }
}
