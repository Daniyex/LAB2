import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/core/widgets/async_state_view.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('AsyncStateView shows retry on error', (tester) async {
    var retried = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AsyncStateView<Country>(
          loading: false,
          error: 'Server unavailable',
          items: const [],
          onRetry: () async {
            retried = true;
          },
          itemBuilder: (_, item) => Text(item.name),
          emptyMessage: 'No countries',
        ),
      ),
    ));
    expect(find.text('Server unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, isTrue);
  });
}
