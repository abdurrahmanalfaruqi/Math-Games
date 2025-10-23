part of 'marble_bloc.dart';

class MarbleState {
  final int dividend;
  final int divisor;
  final int result;
  final List<Marble> marbles;
  final Map<String, List<int>> boxGroups;
  final Map<String, dynamic> groups;
  final Map<String, Rect> targetRects; // posisi kotak
  final bool? isCorrect;

  MarbleState({
    required this.dividend,
    required this.divisor,
    required this.result,
    required this.marbles,
    required this.groups,
    required this.boxGroups,
    required this.targetRects,
    this.isCorrect,
  });

  factory MarbleState.initial() {
    return MarbleState(
      dividend: 9,
      divisor: 3,
      result: 3,
      marbles: const [],
      groups: const {},
      boxGroups: const {'Red': [], 'Yellow': [], 'Green': []},
      targetRects: const {},
      isCorrect: null,
    );
  }

  MarbleState copyWith({
    int? dividend,
    int? divisor,
    int? result,
    List<Marble>? marbles,
    Map<String, dynamic>? groups,
    Map<String, List<int>>? boxGroups,
    Map<String, Rect>? targetRects,
    bool? isCorrect,
  }) {
    return MarbleState(
      dividend: dividend ?? this.dividend,
      divisor: divisor ?? this.divisor,
      result: result ?? this.result,
      marbles: marbles ?? this.marbles,
      groups: groups ?? this.groups,
      boxGroups: boxGroups ?? this.boxGroups,
      targetRects: targetRects ?? this.targetRects,
      isCorrect: isCorrect,
    );
  }
}

/// 🪄 Model bola
class Marble {
  final int id;
  final Offset position;
  final String? groupId;
  final Color? color;

  Marble({
    required this.id,
    required this.position,
    this.groupId,
    this.color,
  });

  Marble copyWith({
    Offset? position,
    String? groupId,
    Color? color,
  }) {
    return Marble(
      id: id,
      position: position ?? this.position,
      groupId: groupId ?? this.groupId,
      color: color ?? this.color,
    );
  }
}
