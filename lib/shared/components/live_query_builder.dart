import 'package:flutter/widgets.dart';

import '../../data/live_query.dart';

/// Creates a [LiveQuery], rebuilds with its results and disposes it.
///
/// Give it a [key] made of the query's parameters, so that new parameters
/// start a new query.
class LiveQueryBuilder<T> extends StatefulWidget {
  const LiveQueryBuilder({super.key, required this.create, required this.builder});

  final LiveQuery<T> Function() create;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<LiveQueryBuilder<T>> createState() => _LiveQueryBuilderState<T>();
}

class _LiveQueryBuilderState<T> extends State<LiveQueryBuilder<T>> {
  late final LiveQuery<T> _query = widget.create();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _query,
    builder: (context, value, _) => widget.builder(context, value),
  );
}
