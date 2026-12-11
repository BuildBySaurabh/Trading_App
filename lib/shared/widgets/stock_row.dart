import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../models/stock.dart';
import 'live_price.dart';
import 'price_chart.dart';

/// Symbol, company, sparkline and live price. The static parts never rebuild
/// on market ticks.
class StockRow extends StatelessWidget {
  const StockRow({
    super.key,
    required this.stock,
    this.onTap,
    this.leading,
    this.trailing,
  });

  final Stock stock;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: AppColors.hover,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.symbol,
                        style: AppTextStyles.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        stock.name,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Hide the sparkline when space is tight.
                if (constraints.maxWidth >= 330 && trailing == null) ...[
                  const SizedBox(width: 12),
                  PriceChart(symbol: stock.symbol, width: 56),
                ],
                const SizedBox(width: 12),
                LivePrice(symbol: stock.symbol),
                if (trailing != null) ...[const SizedBox(width: 4), trailing!],
              ],
            );
          },
        ),
      ),
    );
  }
}
