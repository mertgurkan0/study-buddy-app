import '../../../study_sets/domain/models/study_item.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_type.dart';
import 'quiz_strategy.dart';

/// Strategy implementation for matching pairs quiz type.
///
/// In matching mode:
/// - All term/definition pairs are displayed simultaneously
/// - User taps a term then taps a definition to match
/// - Correct matches are locked, incorrect matches reset
/// - Game completes when all pairs are matched
///
/// This strategy generates one "question" per pair. The matching
/// game logic is handled by the screen, not the strategy.
class MatchingStrategy implements QuizStrategy {
  /// Creates a MatchingStrategy instance.
  const MatchingStrategy();

  @override
  String get name => 'Matching Pairs';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    if (items.isEmpty) return [];

    // For matching, we shuffle items but keep pairs intact
    final shuffled = List.of(items)..shuffle();

    // Apply limit if specified
    final selected = limit != null && limit < shuffled.length
        ? shuffled.take(limit).toList()
        : shuffled;

    // Generate one question per item - each represents a pair to match
    return selected.map((item) => _buildQuestion(item)).toList();
  }

  QuizQuestion _buildQuestion(StudyItem item) {
    return QuizQuestion(
      studyItemId: item.id,
      term: item.term,
      definition: item.definition,
      questionType: QuizType.matching,
    );
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    // For matching, we check if the user-selected definition
    // matches the correct definition for the term.
    // userAnswer is the definition the user selected.
    return question.definition == userAnswer;
  }

  /// Validates a term-definition pair match.
  ///
  /// [termId] - The study item ID of the selected term
  /// [definitionId] - The study item ID of the selected definition
  ///
  /// Returns true if the term and definition belong to the same study item.
  bool validateMatch(int termId, int definitionId) {
    return termId == definitionId;
  }
}
