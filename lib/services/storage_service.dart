import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../models/app_settings.dart';
import '../models/portfolio.dart';
import '../models/watchlist.dart';

/// Minimal string store, so tests can run without a device.
abstract class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
}

class HiveKeyValueStore implements KeyValueStore {
  HiveKeyValueStore(this._box);

  final Box<String> _box;

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);
}

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  String? read(String key) => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

/// Typed JSON persistence. Written only on user actions, never on ticks.
class StorageService {
  StorageService(this._store);

  static const String accountKey = 'account';
  static const String watchlistsKey = 'watchlists';
  static const String settingsKey = 'settings';

  final KeyValueStore _store;

  /// Human readable problems found while loading saved data.
  final List<String> warnings = [];

  Account loadAccount() =>
      _load(
        accountKey,
        (json) => Account.fromJson(json as Map<String, dynamic>),
      ) ??
      Account.initial();

  Future<void> saveAccount(Account account) =>
      _store.write(accountKey, jsonEncode(account.toJson()));

  /// Null on first launch, which differs from "the user deleted every list".
  List<Watchlist>? loadWatchlists() => _load(
        watchlistsKey,
        (json) => (json as List<dynamic>)
            .map((e) => Watchlist.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<void> saveWatchlists(List<Watchlist> lists) => _store.write(
        watchlistsKey,
        jsonEncode(lists.map((w) => w.toJson()).toList()),
      );

  AppSettings loadSettings() =>
      _load(
        settingsKey,
        (json) => AppSettings.fromJson(json as Map<String, dynamic>),
      ) ??
      const AppSettings();

  Future<void> saveSettings(AppSettings settings) =>
      _store.write(settingsKey, jsonEncode(settings.toJson()));

  T? _load<T>(String key, T Function(Object? json) decode) {
    final raw = _store.read(key);
    if (raw == null) return null;
    try {
      return decode(jsonDecode(raw));
    } catch (_) {
      // Keep the unreadable text for recovery instead of overwriting it.
      _store.write('${key}_corrupt', raw);
      final warning = 'Saved $key could not be read and was reset.';
      if (!warnings.contains(warning)) warnings.add(warning);
      return null;
    }
  }
}
