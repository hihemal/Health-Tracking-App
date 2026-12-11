import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:htrack26/screens/education/health_education_screen.dart';

void main() {
  group('Health Education Screen Tests', () {
    testWidgets('Displays the Health Education screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HealthEducationScreen()));

      expect(find.text('Health Education'), findsOneWidget);
      expect(find.text('Learn. Understand. Stay Healthy.'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
    });

    testWidgets('Search filters articles by title', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HealthEducationScreen()));

      await tester.enterText(find.byType(TextField), 'blood');

      await tester.pumpAndSettle();

      expect(find.text('Understanding Blood Pressure'), findsOneWidget);
      expect(find.text('Understanding Heart Health'), findsNothing);
    });

    testWidgets('Category filter displays relevant articles', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HealthEducationScreen()));

      await tester.tap(find.text('Diabetes').first);
      await tester.pumpAndSettle();

      expect(find.text('Introduction to Diabetes'), findsOneWidget);
      expect(find.text('Healthy Habits for Blood Sugar'), findsOneWidget);
      expect(find.text('Understanding Heart Health'), findsNothing);
    });

    testWidgets('Displays article details when an article is opened', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: HealthEducationScreen()));

      await tester.tap(find.text('Understanding Heart Health'));
      await tester.pumpAndSettle();

      expect(find.text('Article Details'), findsOneWidget);
      expect(find.text('Disclaimer'), findsOneWidget);
      expect(find.text('Back to Articles'), findsOneWidget);
    });
  });
}
