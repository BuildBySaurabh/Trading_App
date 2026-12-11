import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'app/app.dart';
import 'app/theme/app_theme.dart';
import 'providers/storage_provider.dart';
import 'services/storage_service.dart';
import 'shared/widgets/empty_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _start();
}

Future<void> _start() async {
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>('trading_app');
    final storage = StorageService(HiveKeyValueStore(box));
    runApp(
      ProviderScope(
        overrides: [storageProvider.overrideWithValue(storage)],
        child: const TradingApp(),
      ),
    );
  } catch (error) {
    runApp(_StartupError(error: error));
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        body: EmptyState(
          icon: Icons.storage_outlined,
          title: 'Could not open local storage',
          message: '$error',
          actionLabel: 'Retry',
          onAction: _start,
        ),
      ),
    );
  }
}
