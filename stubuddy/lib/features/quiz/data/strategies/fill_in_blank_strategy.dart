import '../../../study_sets/domain/models/study_item.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_type.dart';
import 'quiz_strategy.dart';

/// Strategy implementation for fill-in-the-blank quiz type.
///
/// In fill-in-the-blank mode:
/// - The definition is shown as the clue/prompt
/// - The user must type the term to fill in the blank
/// - Answers are validated case-insensitively with trimmed whitespace
class FillInBlankStrategy implements QuizStrategy {
  /// Creates a FillInBlankStrategy instance.
  const FillInBlankStrategy();

  @override
  String get name => 'Fill in the Blank';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    if (items.isEmpty) return [];

    // Shuffle items for randomization
    final shuffled = List.of(items)..shuffle();

    // Apply limit if specified
    final selected = limit != null && limit < shuffled.length
        ? shuffled.take(limit).toList()
        : shuffled;

    // Generate questions
    return selected.map((item) => _buildQuestion(item)).toList();
  }

  QuizQuestion _buildQuestion(StudyItem item) {
    return QuizQuestion(
      studyItemId: item.id,
      term: item.term, // The correct answer
      definition: item.definition, // Shown as the clue/prompt
      questionType: QuizType.fillInBlank,
    );
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    // Case-insensitive comparison with trimmed whitespace
    return question.term.toLowerCase().trim() ==
        userAnswer.toLowerCase().trim();
  }
}
