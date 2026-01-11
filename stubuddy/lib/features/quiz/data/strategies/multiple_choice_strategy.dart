import '../../../study_sets/domain/models/study_item.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_type.dart';
import 'quiz_strategy.dart';

/// Strategy implementation for multiple choice quiz type.
///
/// In multiple choice mode:
/// - The definition is shown as the question
/// - 4 answer options are displayed (1 correct term + 3 distractors)
/// - Options are shuffled so correct answer position varies
/// - Answers are validated by exact term match
class MultipleChoiceStrategy implements QuizStrategy {
  /// Creates a MultipleChoiceStrategy instance.
  const MultipleChoiceStrategy();

  @override
  String get name => 'Multiple Choice';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    if (items.isEmpty) return [];

    // Shuffle items for randomization (FR17)
    final shuffled = List.of(items)..shuffle();

    // Apply limit if specified
    final selected = limit != null && limit < shuffled.length
        ? shuffled.take(limit).toList()
        : shuffled;

    // Generate questions with options
    return selected
        .map((item) => _buildQuestion(item, items))
        .toList();
  }

  QuizQuestion _buildQuestion(StudyItem item, List<StudyItem> allItems) {
    return QuizQuestion(
      studyItemId: item.id,
      term: item.term, // The correct answer
      definition: item.definition, // Shown as the question
      questionType: QuizType.multipleChoice,
      options: _generateOptions(item, allItems),
    );
  }

  /// Generates 4 answer options (1 correct + 3 distractors).
  ///
  /// The correct term is always included, and 3 distractor terms are
  /// randomly selected from other items in the set. Options are shuffled
  /// so the correct answer position varies.
  List<String> _generateOptions(StudyItem correct, List<StudyItem> allItems) {
    // Start with correct term
    final options = <String>[correct.term];

    // Get other items (exclude correct item)
    final others = allItems
        .where((item) => item.id != correct.id)
        .toList()
      ..shuffle();

    // Take up to 3 distractors (fewer if not enough items in set)
    // Note: Quiz setup requires minimum 4 items, so this handles gracefully
    final distractors = others.take(3).map((item) => item.term).toList();
    options.addAll(distractors);

    // Shuffle so correct answer position varies
    options.shuffle();

    return options;
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    // Exact term match for multiple choice
    return question.term == userAnswer;
  }
}
