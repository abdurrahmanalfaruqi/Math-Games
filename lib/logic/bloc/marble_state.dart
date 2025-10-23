

part of 'marble_bloc.dart';
class MarbleState {
  final QuestionModel question;
  final List<int> pool;
  final List<int> red;
  final List<int> yellow;
  final List<int> green;
  final bool? isCorrect;
  final Set<String> wrongBins;

  MarbleState({
    required this.question,
    required this.pool,
    required this.red,
    required this.yellow,
    required this.green,
    this.isCorrect,
    this.wrongBins = const {},
  });

  MarbleState copyWith({
    QuestionModel? question,
    List<int>? pool,
    List<int>? red,
    List<int>? yellow,
    List<int>? green,
    bool? isCorrect,
    Set<String>? wrongBins,
  }) {
    return MarbleState(
      question: question ?? this.question,
      pool: pool ?? this.pool,
      red: red ?? this.red,
      yellow: yellow ?? this.yellow,
      green: green ?? this.green,
      isCorrect: isCorrect,
      wrongBins: wrongBins ?? this.wrongBins,
    );
  }
}
