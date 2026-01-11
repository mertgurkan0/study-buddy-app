import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/shared/widgets/stu_card.dart';

void main() {
  group('StuCard', () {
    testWidgets('renders child content', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('applies default padding', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              child: Text('Padded'),
            ),
          ),
        ),
      );

      final padding = tester.widget<Padding>(
        find.ancestor(
          of: find.text('Padded'),
          matching: find.byType(Padding),
        ).first,
      );
      expect(padding.padding, equals(const EdgeInsets.all(16)));
    });

    testWidgets('applies custom padding', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              padding: EdgeInsets.all(24),
              child: Text('Custom Padding'),
            ),
          ),
        ),
      );

      final padding = tester.widget<Padding>(
        find.ancestor(
          of: find.text('Custom Padding'),
          matching: find.byType(Padding),
        ).first,
      );
      expect(padding.padding, equals(const EdgeInsets.all(24)));
    });

    testWidgets('is tappable when onTap is provided', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StuCard(
              onTap: () => tapped = true,
              child: const Text('Tap Card'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Card'));
      expect(tapped, isTrue);
    });

    testWidgets('has InkWell when onTap is provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StuCard(
              onTap: () {},
              child: const Text('With InkWell'),
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('has no InkWell when onTap is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              child: Text('No InkWell'),
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('uses Material widget with elevation', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              elevation: 4,
              child: Text('Elevated'),
            ),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find.ancestor(
          of: find.text('Elevated'),
          matching: find.byType(Material),
        ).first,
      );
      expect(material.elevation, equals(4));
    });

    testWidgets('has rounded corners', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StuCard(
              borderRadius: 20,
              child: Text('Rounded'),
            ),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find.ancestor(
          of: find.text('Rounded'),
          matching: find.byType(Material),
        ).first,
      );
      final shape = material.shape as RoundedRectangleBorder;
      expect(
        shape.borderRadius,
        equals(BorderRadius.circular(20)),
      );
    });
  });
}
