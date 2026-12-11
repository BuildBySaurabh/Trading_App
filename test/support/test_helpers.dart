import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/storage_provider.dart';
import 'package:trading_app/services/market_data_service.dart';
import 'package:trading_app/services/storage_service.dart';

Decimal d(String value) => Decimal.parse(value);

/// A feed that only moves when a test calls tick().
MarketDataService manualFeed() => MarketDataService(random: Random(42));

ProviderContainer createContainer(
  KeyValueStore store,
  MarketDataService feed,
) =>
    ProviderContainer(
      overrides: [
        storageProvider.overrideWithValue(StorageService(store)),
        marketServiceProvider.overrideWithValue(feed),
      ],
    );
