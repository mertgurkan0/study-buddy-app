/// Quiz feature barrel export.
///
/// Exposes public APIs for the quiz functionality.
library;

// Domain models
export 'domain/models/quiz_answer.dart';
export 'domain/models/quiz_question.dart';
export 'domain/models/quiz_results_data.dart';
export 'domain/models/quiz_session_state.dart';
export 'domain/models/quiz_type.dart';

// Data layer
export 'data/quiz_engine.dart';
export 'data/strategies/fill_in_blank_strategy.dart';
export 'data/strategies/flashcard_strategy.dart';
export 'data/strategies/matching_strategy.dart';
export 'data/strategies/multiple_choice_strategy.dart';
export 'data/strategies/quiz_strategy.dart';

// Providers
export 'presentation/providers/quiz_session_provider.dart';

// Screens
export 'presentation/screens/fill_in_blank_quiz_screen.dart';
export 'presentation/screens/flashcard_quiz_screen.dart';
export 'presentation/screens/matching_quiz_screen.dart';
export 'presentation/screens/multiple_choice_quiz_screen.dart';
export 'presentation/screens/quiz_results_screen.dart';
export 'presentation/screens/quiz_setup_screen.dart';

// Widgets
export 'presentation/widgets/flashcard_widget.dart';
export 'presentation/widgets/quiz_type_card.dart';
