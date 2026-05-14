import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yts/main.dart';

void main() {
  testWidgets('App renders successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const YTSTaxiApp());

    // Verify app renders
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
