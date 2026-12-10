import 'package:flutter/material.dart';

class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.items,
    required this.onRetry,
    required this.itemBuilder,
    required this.emptyMessage,
    this.stale = false,
  });

  final bool loading;
  final String? error;
  final List<T> items;
  final Future<void> Function() onRetry;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    if (loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emptyMessage),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Refresh')),
          ],
        ),
      );
    }
    return Column(
      children: [
        if (stale)
          MaterialBanner(
            content: const Text('Offline: showing your last saved countries'),
            actions: [
              TextButton(onPressed: onRetry, child: const Text('Retry'))
            ],
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRetry,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  itemBuilder(context, items[index]),
            ),
          ),
        ),
      ],
    );
  }
}
