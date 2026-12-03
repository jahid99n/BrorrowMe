import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'item_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController(text: app.query);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _filter(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.lightTeal : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: active ? AppColors.teal : AppColors.border),
          ),
          child: Row(children: [
            Expanded(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: active ? AppColors.darkTeal : AppColors.text)),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final results = app.searchResults;
          final mineMode = app.searchMode == 1 || app.searchMode == 3;
          return MaxWidth(
            width: 700,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    const Text('Search & Filter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        _ctrl.clear();
                        app.resetFilters();
                        FocusScope.of(context).unfocus();
                      },
                      child: const Text('Reset'),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ctrl,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search items...',
                      suffixIcon: _ctrl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _ctrl.clear();
                                app.query = '';
                                app.update();
                              },
                            ),
                    ),
                    onChanged: (v) {
                      app.query = v;
                      app.update();
                    },
                  ),
                  const SizedBox(height: 12),
                  PillTabs(
                    labels: const ['Buy', 'Sell', 'Borrow', 'Lend'],
                    selected: app.searchMode,
                    onChanged: (i) {
                      app.searchMode = i;
                      app.update();
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    _filter(app.category == 'All' ? 'Category: All' : app.category, app.category != 'All',
                        () async {
                      final v = await pickOption(context, 'Category', ['All', ...categories], app.category);
                      if (v != null) {
                        app.category = v;
                        app.update();
                      }
                    }),
                    const SizedBox(width: 10),
                    _filter(app.maxKm == null ? 'Any distance' : 'Within ${app.maxKm!.toStringAsFixed(0)} km',
                        app.maxKm != null, () async {
                      final cur = app.maxKm == null ? 'Any distance' : 'Within ${app.maxKm!.toStringAsFixed(0)} km';
                      final v = await pickOption(context, 'Distance',
                          ['Any distance', 'Within 1 km', 'Within 3 km', 'Within 5 km'], cur);
                      if (v != null) {
                        app.maxKm = v == 'Any distance' ? null : double.parse(v.split(' ')[1]);
                        app.update();
                      }
                    }),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    _filter(app.conditionFilter == 'Any' ? 'Condition: Any' : app.conditionFilter,
                        app.conditionFilter != 'Any', () async {
                      final v = await pickOption(context, 'Condition', ['Any', ...conditions], app.conditionFilter);
                      if (v != null) {
                        app.conditionFilter = v;
                        app.update();
                      }
                    }),
                    const SizedBox(width: 10),
                    _filter(app.maxPrice == null ? 'Price: Any' : 'Under \$${app.maxPrice!.toStringAsFixed(0)}',
                        app.maxPrice != null, () async {
                      final cur = app.maxPrice == null ? 'Any price' : 'Under \$${app.maxPrice!.toStringAsFixed(0)}';
                      final v = await pickOption(
                          context, 'Price', ['Any price', 'Under \$15', 'Under \$25', 'Under \$50'], cur);
                      if (v != null) {
                        app.maxPrice = v == 'Any price' ? null : double.parse(v.split('\$')[1]);
                        app.update();
                      }
                    }),
                  ]),
                  const SizedBox(height: 14),
                  Text(
                    mineMode
                        ? '${results.length} of your ${app.searchMode == 1 ? 'items for sale' : 'items for lending'}'
                        : '${results.length} item${results.length == 1 ? '' : 's'} match your filters',
                    style: const TextStyle(color: AppColors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                ]),
              ),
              Expanded(
                child: results.isEmpty
                    ? _empty(context, mineMode)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: results.length,
                        itemBuilder: (context, i) => ItemRow(
                          results[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ItemDetailsScreen(item: results[i])),
                          ),
                        ),
                      ),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context, bool mineMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.search_off, size: 56, color: AppColors.teal),
          const SizedBox(height: 12),
          Text(mineMode ? 'You have not listed any items here yet.' : 'No items match your search.',
              textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(mineMode ? 'Post an item so neighbours can find it.' : 'Try changing or resetting the filters.',
              textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey)),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () {
                if (mineMode) {
                  app.goTab(2);
                } else {
                  _ctrl.clear();
                  app.resetFilters();
                }
              },
              child: Text(mineMode ? 'Post an item' : 'Reset filters'),
            ),
          ),
        ]),
      ),
    );
  }
}
