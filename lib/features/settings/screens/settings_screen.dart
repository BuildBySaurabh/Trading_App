import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../providers/market_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/panel.dart';

/// Developer settings: feed speed, a measured tick rate and account reset.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset account?'),
        content: const Text(
          'The wallet returns to ₹1,00,000 and all holdings and orders are '
          'deleted. Watchlists are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.negative),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(accountProvider.notifier).reset();
      if (context.mounted) context.showMessage('Account reset');
    } on TradeException catch (e) {
      if (context.mounted) context.showMessage(e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(settingsProvider.select((s) => s.updatesPerSecond));
    final settings = ref.read(settingsProvider.notifier);
    const normal = AppConstants.normalUpdatesPerSecond;
    const stress = AppConstants.stressUpdatesPerSecond;

    return Scaffold(
      appBar: AppBar(title: const Text('Developer settings')),
      body: SafeArea(
        top: false,
        child: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Market feed', style: AppTextStyles.symbol),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Normal · $normal/s'),
                        selected: rate == normal,
                        onSelected: (_) => settings.setUpdatesPerSecond(normal),
                      ),
                      ChoiceChip(
                        label: const Text('Stress · $stress/s'),
                        selected: rate == stress,
                        onSelected: (_) => settings.setUpdatesPerSecond(stress),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Custom: $rate updates per second per stock',
                    style: AppTextStyles.caption,
                  ),
                  Slider(
                    value: rate.toDouble(),
                    min: AppConstants.minUpdatesPerSecond.toDouble(),
                    max: AppConstants.maxUpdatesPerSecond.toDouble(),
                    divisions: AppConstants.maxUpdatesPerSecond -
                        AppConstants.minUpdatesPerSecond,
                    label: '$rate/s',
                    onChanged: (v) => settings.setUpdatesPerSecond(v.round()),
                  ),
                  const _MeasuredRate(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Account', style: AppTextStyles.symbol),
                  const SizedBox(height: 6),
                  const Text(
                    'Start the demonstration again from a clean wallet.',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.negative,
                    ),
                    onPressed: () => _reset(context, ref),
                    child: const Text('Reset account'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// Counts real feed ticks once per second to verify the configured rate.
/// This timer only reads a counter; it does not generate market data.
class _MeasuredRate extends ConsumerStatefulWidget {
  const _MeasuredRate();

  @override
  ConsumerState<_MeasuredRate> createState() => _MeasuredRateState();
}

class _MeasuredRateState extends ConsumerState<_MeasuredRate> {
  Timer? _timer;
  final Stopwatch _watch = Stopwatch();
  int _lastCount = 0;
  double? _measured;

  @override
  void initState() {
    super.initState();
    _lastCount = ref.read(marketServiceProvider).tickCount;
    _watch.start();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      final count = ref.read(marketServiceProvider).tickCount;
      final seconds = _watch.elapsedMicroseconds / 1000000;
      setState(() {
        _measured = seconds == 0 ? null : (count - _lastCount) / seconds;
      });
      _lastCount = count;
      _watch.reset();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _measured == null
          ? 'Measuring actual rate…'
          : 'Measured: ${_measured!.toStringAsFixed(1)} ticks per second',
      style: AppTextStyles.caption,
    );
  }
}
