import '../../../study_sets/domain/models/study_item.dart';
import '../../domain/models/quiz_question.dart';

/// Abstract strategy interface for quiz types.
///
/// Defines the contract that all quiz type implementations must follow.
/// Uses the Strategy Pattern to allow different quiz behaviors
/// to be selected at runtime.
///
/// Implementations:
/// - FlashcardStrategy (Story 3-3)
/// - FillInBlankStrategy (Story 3-4)
/// - MultipleChoiceStrategy (Story 3-5)
/// - MatchingStrategy (Story 3-6)
abstract class QuizStrategy {
  /// Display name for this quiz type (e.g., "Flashcards", "Fill in the Blank")
  String get name;

  /// Generate quiz questions from the provided study items.
  ///
  /// [items] - The study items to create questions from
  /// [limit] - Optional limit on number of questions to generate
  ///
  /// Returns a list of [QuizQuestion] objects ready for the quiz session.
  /// The implementation determines how questions are formatted
  /// (e.g., flashcards show term first, fill-in-blank shows definition).
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit});

  /// Validate a user's answer against the correct answer.
  ///
  /// [question] - The question being answered
  /// [userAnswer] - The user's response
  ///
  /// Returns true if the answer is correct, false otherwise.
  /// Implementations may apply their own matching logic
  /// (e.g., case-insensitive, partial matching).
  bool validateAnswer(QuizQuestion question, String userAnswer);
}
