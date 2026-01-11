import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/widgets/study_item_tile.dart';
import 'package:stubuddy/shared/widgets/stu_card.dart';

void main() {
  group('StudyItemTile', () {
    const testItem = StudyItem(
      id: 1,
      studySetId: 1,
      term: 'Photosynthesis',
      definition: 'The process by which plants convert sunlight into energy',
    );

    Widget buildTestWidget({
      StudyItem item = testItem,
      VoidCallback? onTap,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: StudyItemTile(
            item: item,
            onTap: onTap,
          ),
        ),
      );
    }

    testWidgets('displays term prominently', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Photosynthesis'), findsOneWidget);
    });

    testWidgets('displays definition below term', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(
        find.text('The process by which plants convert sunlight into energy'),
        findsOneWidget,
      );
    });

    testWidgets('uses StuCard for styling', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(StuCard), findsOneWidget);
    });

    testWidgets('term has bold styling', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final termWidget = tester.widget<Text>(find.text('Photosynthesis'));
      expect(termWidget.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestWidget(onTap: () => tapped = true));

      await tester.tap(find.byType(StudyItemTile));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('handles long term text', (tester) async {
      const longTermItem = StudyItem(
        id: 2,
        studySetId: 1,
        term: 'This is a very long term that should still display correctly',
        definition: 'Short definition',
      );

      await tester.pumpWidget(buildTestWidget(item: longTermItem));

      expect(
        find.text(
          'This is a very long term that should still display correctly',
        ),
        findsOneWidget,
      );
    });

    testWidgets('handles long definition text', (tester) async {
      const longDefItem = StudyItem(
        id: 3,
        studySetId: 1,
        term: 'Short term',
        definition:
            'This is a very long definition that explains the term in great detail and should wrap correctly across multiple lines',
      );

      await tester.pumpWidget(buildTestWidget(item: longDefItem));

      expect(
        find.textContaining('This is a very long definition'),
        findsOneWidget,
      );
    });
  });
}
