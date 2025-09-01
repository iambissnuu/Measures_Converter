import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:measures_converter/main.dart'; // Make sure pubspec.yaml name is 'measures_converter'

void main() {
  testWidgets('App loads and shows core UI', (tester) async {
    await tester.pumpWidget(const MeasuresConverterApp());

    // AppBar title
    expect(find.text('Measures Converter'), findsOneWidget);
    // Core labels/buttons
    expect(find.text('Value'), findsOneWidget);
    expect(find.text('Convert'), findsOneWidget);
  });

  testWidgets('Invalid input shows validation message', (tester) async {
    await tester.pumpWidget(const MeasuresConverterApp());

    // Enter invalid text into the value field
    final valueField = find.byType(TextField);
    await tester.enterText(valueField, 'abc');

    // Tap Convert
    await tester.tap(find.text('Convert'));
    await tester.pump();

    // We should see the error message from main.dart
    expect(find.text('Invalid number format.'), findsOneWidget);
  });
}