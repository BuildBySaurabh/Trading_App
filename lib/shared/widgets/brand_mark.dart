import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

/// Logo square and, optionally, the app name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.showName = true});

  final bool showName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.show_chart, color: Colors.white, size: 22),
        ),
        if (showName) ...[
          const SizedBox(width: 10),
          const Text(AppConstants.appName, style: AppTextStyles.title),
        ],
      ],
    );
  }
}
