class QuestionModel {
  final int dividend;
  final int divisor;
  final int result;

  QuestionModel({
    required this.dividend,
    required this.divisor,
  }) : result = dividend ~/ divisor;

  static QuestionModel generate() {
    final divisor = 3;
    final result = 4 + (DateTime.now().millisecond % 7); // random 4–10
    final dividend = divisor * result;
    return QuestionModel(dividend: dividend, divisor: divisor);
  }
}
