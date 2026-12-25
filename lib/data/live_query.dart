import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_database.dart';

/// A query result that re-runs whenever one of its [tables] changes.
///
/// Widgets render it declaratively with a `ValueListenableBuilder`. Whoever
/// creates a query must [dispose] it.
class LiveQuery<T> extends ValueNotifier<T> {
  LiveQuery(
    AppDatabase database, {
    required Set<String> tables,
    required T initialValue,
    required this._query,
  }) : super(initialValue) {
    _subscription = database.changes
        .where((changed) => changed.any(tables.contains))
        .listen((_) => _refresh());
    _refresh();
  }

  final Future<T> Function() _query;
  late final StreamSubscription<void> _subscription;
  int _latestRun = 0;
  bool _disposed = false;

  Future<void> _refresh() async {
    final run = ++_latestRun;
    final result = await _query();
    // Skip results that arrive late or were overtaken by a newer run.
    if (!_disposed && run == _latestRun) value = result;
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
