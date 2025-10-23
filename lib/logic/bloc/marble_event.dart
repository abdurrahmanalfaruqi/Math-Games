part of 'marble_bloc.dart';

abstract class MarbleEvent {}

class GenerateNewQuestionEvent extends MarbleEvent {}

class MoveMarbleEvent extends MarbleEvent {
  final int id;
  final String target; // red, yellow, green, pool
  MoveMarbleEvent(this.id, this.target);
}

class CheckAnswerEvent extends MarbleEvent {}
