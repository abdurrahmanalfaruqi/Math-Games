import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/data/models/question_model.dart';

part 'marble_event.dart';
part 'marble_state.dart';

class MarbleBloc extends Bloc<MarbleEvent, MarbleState> {
  MarbleBloc()
      : super(MarbleState(
          question: QuestionModel.generate(),
          pool: [],
          red: [],
          yellow: [],
          green: [],
        )) {
    on<GenerateNewQuestionEvent>(_onNewQuestion);
    on<MoveMarbleEvent>(_onMove);
    on<CheckAnswerEvent>(_onCheck);
  }

  void _onNewQuestion(
      GenerateNewQuestionEvent event, Emitter<MarbleState> emit) {
    final q = QuestionModel.generate();
    final pool = List<int>.generate(q.dividend, (i) => i);
    emit(MarbleState(
      question: q,
      pool: pool,
      red: [],
      yellow: [],
      green: [],
    ));
  }

  void _onMove(MoveMarbleEvent event, Emitter<MarbleState> emit) {
    final newPool = List<int>.from(state.pool);
    final newRed = List<int>.from(state.red);
    final newYellow = List<int>.from(state.yellow);
    final newGreen = List<int>.from(state.green);

    // Hapus dari semua list dulu
    newPool.remove(event.id);
    newRed.remove(event.id);
    newYellow.remove(event.id);
    newGreen.remove(event.id);

    switch (event.target) {
      case 'pool':
        newPool.add(event.id);
        break;
      case 'red':
        newRed.add(event.id);
        break;
      case 'yellow':
        newYellow.add(event.id);
        break;
      case 'green':
        newGreen.add(event.id);
        break;
    }

    emit(state.copyWith(
      pool: newPool,
      red: newRed,
      yellow: newYellow,
      green: newGreen,
      isCorrect: null,
    ));
  }

  void _onCheck(CheckAnswerEvent event, Emitter<MarbleState> emit) {
    final q = state.question;
    final wrong = <String>{};

    if (state.red.length != q.result) wrong.add('red');
    if (state.yellow.length != q.result) wrong.add('yellow');
    if (state.green.length != q.result) wrong.add('green');
    if (state.pool.isNotEmpty) wrong.add('pool');

    emit(state.copyWith(
      isCorrect: wrong.isEmpty,
      wrongBins: wrong,
    ));
  }
}
