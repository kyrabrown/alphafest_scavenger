// lib/miniGames/trivia_question.dart

class TriviaQuestion {
  final String question;
  final List<String> options; // e.g., ["1. Four", "2. Three", "3. Five", "4. Two"]
  final int correctAnswerIndex; // The index of the correct answer in the options list

  TriviaQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  /// The number of taps corresponding to the correct answer.
  /// We add 1 because taps are 1-based, but list indices are 0-based.
  int get correctAnswerTaps => correctAnswerIndex + 1;
}