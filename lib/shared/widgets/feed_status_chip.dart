import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/settings_provider.dart';

/// Shows the feed rate and opens developer settings.
class FeedStatusChip extends ConsumerWidget {
  const FeedStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(settingsProvider.select((s) => s.updatesPerSecond));
    final stress = rate >= AppConstants.stressUpdatesPerSecond;
    final color = stress ? AppColors.warning : AppColors.accent;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: 'Simulated feed settings',
        child: ActionChip(
          avatar: Icon(Icons.sensors, size: 15, color: color),
          label: Text(
            '${stress ? 'STRESS' : 'SIM'} $rate/s',
            style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          onPressed: () => context.push(Routes.settings),
        ),
      ),
    );
  }
}
