import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/shared/widgets/stu_mascot.dart';

void main() {
  group('StuMascot', () {
    testWidgets('renders with default happy mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(),
          ),
        ),
      );

      // Widget should exist
      expect(find.byType(StuMascot), findsOneWidget);
    });

    testWidgets('renders with happy mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.happy),
          ),
        ),
      );

      expect(find.byType(StuMascot), findsOneWidget);
    });

    testWidgets('renders with thinking mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.thinking),
          ),
        ),
      );

      expect(find.byType(StuMascot), findsOneWidget);
    });

    testWidgets('renders with celebrating mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.celebrating),
          ),
        ),
      );

      expect(find.byType(StuMascot), findsOneWidget);
    });

    testWidgets('respects custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(size: 120),
          ),
        ),
      );

      // Find the Image widget created by StuMascot
      final mascot = tester.widget<StuMascot>(find.byType(StuMascot));
      expect(mascot.size, equals(120));
    });

    testWidgets('uses default size of 80', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(),
          ),
        ),
      );

      final mascot = tester.widget<StuMascot>(find.byType(StuMascot));
      expect(mascot.size, equals(80));
    });

    testWidgets('shows placeholder when image not available', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.happy),
          ),
        ),
      );

      // Wait for image error to trigger placeholder
      await tester.pumpAndSettle();

      // The placeholder uses a Container with icon
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('shows happy icon in placeholder for happy mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.happy),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show the happy icon in placeholder
      expect(find.byIcon(Icons.sentiment_satisfied_alt), findsOneWidget);
    });

    testWidgets('shows thinking icon in placeholder for thinking mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.thinking),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.psychology), findsOneWidget);
    });

    testWidgets('shows celebrating icon in placeholder for celebrating mood', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuMascot(mood: StuMascotMood.celebrating),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.celebration), findsOneWidget);
    });
  });
}
