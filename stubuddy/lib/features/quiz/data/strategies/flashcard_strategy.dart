import '../../../study_sets/domain/models/study_item.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_type.dart';
import 'quiz_strategy.dart';

/// Strategy implementation for flashcard quiz type.
///
/// In flashcard mode:
/// - The term is shown on the front of the card
/// - The definition is revealed when the card is flipped
/// - User self-rates as "Got it" or "Need practice"
class FlashcardStrategy implements QuizStrategy {
  /// Creates a FlashcardStrategy instance.
  const FlashcardStrategy();

  @override
  String get name => 'Flashcards';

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
      term: item.term,
      definition: item.definition,
      questionType: QuizType.flashcard,
    );
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    // For flashcards, user self-rates as "correct" or "incorrect"
    // The answer string directly indicates correctness
    return userAnswer.toLowerCase() == 'correct';
  }
}
