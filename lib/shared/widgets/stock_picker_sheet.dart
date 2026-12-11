import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';
import '../../core/constants/stock_catalog.dart';
import '../../models/stock.dart';

/// Searchable list of the catalog, shown inside a bottom sheet.
class StockSearchList extends StatefulWidget {
  const StockSearchList({super.key, required this.title, required this.itemBuilder});

  final String title;
  final Widget Function(BuildContext context, Stock stock) itemBuilder;

  @override
  State<StockSearchList> createState() => _StockSearchListState();
}

class _StockSearchListState extends State<StockSearchList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = StockCatalog.search(_query);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.title, style: AppTextStyles.title),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search symbol or company',
                      prefixIcon: Icon(Icons.search, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Text(
                        'No matching stocks',
                        style: AppTextStyles.caption,
                      ),
                    )
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, i) =>
                          widget.itemBuilder(context, results[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns the chosen symbol, or null if dismissed.
Future<String?> pickStock(
  BuildContext context, {
  String title = 'Choose a stock',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheetContext) => StockSearchList(
      title: title,
      itemBuilder: (context, stock) => ListTile(
        title: Text(stock.symbol, style: AppTextStyles.symbol),
        subtitle: Text(stock.name, style: AppTextStyles.caption),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(sheetContext).pop(stock.symbol),
      ),
    ),
  );
}
