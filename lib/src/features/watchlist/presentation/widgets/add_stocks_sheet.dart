import 'package:flutter/material.dart';

import '../../../../core/mock_market/mock_market.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class AddStocksSheet extends StatefulWidget {
  final String watchlistName;
  final List<String> currentSymbols;

  const AddStocksSheet({
    super.key,
    required this.watchlistName,
    required this.currentSymbols,
  });

  @override
  State<AddStocksSheet> createState() => _AddStocksSheetState();
}

class _AddStocksSheetState extends State<AddStocksSheet> {
  late Set<String> _selected;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.currentSymbols);
  }

  @override
  Widget build(BuildContext context) {
    final allSymbols = MockMarket.initialPrices.keys.toList();
    final filtered = _search.isEmpty
        ? allSymbols
        : allSymbols
              .where((s) => s.toLowerCase().contains(_search.toLowerCase()))
              .toList();

    final addedCount =
        _selected.difference(Set.from(widget.currentSymbols)).length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add to ${widget.watchlistName}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${_selected.length} of ${allSymbols.length} selected',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search symbol',
                prefixIcon:
                    Icon(Icons.search, size: 18, color: AppColors.textTertiary),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Stock list
          Flexible(
            child: StreamBuilder<Map<String, int>>(
              stream: MockMarket.stream,
              builder: (context, snapshot) {
                final prices = snapshot.data ?? MockMarket.initialPrices;
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final symbol = filtered[index];
                    final isChecked = _selected.contains(symbol);
                    final isNew = !widget.currentSymbols.contains(symbol) &&
                        isChecked;
                    final price = prices[symbol] ?? 0;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isChecked) {
                            _selected.remove(symbol);
                          } else {
                            _selected.add(symbol);
                          }
                        });
                      },
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            // Checkbox
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: isChecked
                                    ? AppColors.blue
                                    : Colors.transparent,
                                border: isChecked
                                    ? null
                                    : Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: isChecked
                                  ? const Icon(Icons.check,
                                      size: 14, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            // Symbol
                            Text(
                              symbol,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (isNew) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.blueBadge,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'NEW',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ),
                            ],
                            const Spacer(),
                            // Price
                            Text(
                              formatPrice(price),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Done button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 34),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pop(_selected.toList()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.textPrimary,
                ),
                child: Text(
                  addedCount > 0
                      ? 'Done · $addedCount added'
                      : 'Done',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
