import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/widgets/study_set_card.dart';

void main() {
  group('StudySetCard', () {
    late StudySet testStudySet;

    setUp(() {
      testStudySet = StudySet(
        id: 1,
        title: 'Test Study Set',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemCount: 5,
      );
    });

    Widget buildTestWidget({
      required StudySet studySet,
      VoidCallback? onTap,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: StudySetCard(
            studySet: studySet,
            onTap: onTap,
          ),
        ),
      );
    }

    testWidgets('displays study set title', (tester) async {
      await tester.pumpWidget(buildTestWidget(studySet: testStudySet));

      expect(find.text('Test Study Set'), findsOneWidget);
    });

    testWidgets('displays item count with correct pluralization', (tester) async {
      await tester.pumpWidget(buildTestWidget(studySet: testStudySet));

      expect(find.text('5 items'), findsOneWidget);
    });

    testWidgets('displays singular item count correctly', (tester) async {
      final singleItemSet = testStudySet.copyWith(itemCount: 1);
      await tester.pumpWidget(buildTestWidget(studySet: singleItemSet));

      expect(find.text('1 item'), findsOneWidget);
    });

    testWidgets('displays zero item count message', (tester) async {
      final emptySet = testStudySet.copyWith(itemCount: 0);
      await tester.pumpWidget(buildTestWidget(studySet: emptySet));

      expect(find.text('No items yet'), findsOneWidget);
    });

    testWidgets('shows chevron icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(studySet: testStudySet));

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestWidget(
          studySet: testStudySet,
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(StudySetCard));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('handles long title with ellipsis', (tester) async {
      final longTitleSet = testStudySet.copyWith(
        title: 'This is a very long study set title that should be truncated with ellipsis when it exceeds the available space',
      );
      await tester.pumpWidget(buildTestWidget(studySet: longTitleSet));

      // Should render without overflow error
      expect(find.byType(StudySetCard), findsOneWidget);
    });
  });
}
