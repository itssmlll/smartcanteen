import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_canteen/app.dart';

void main() {
  testWidgets('App boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartCanteenApp()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}