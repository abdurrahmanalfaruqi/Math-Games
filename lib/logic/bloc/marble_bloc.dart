import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'marble_event.dart';
part 'marble_state.dart';

class MarbleBloc extends Bloc<MarbleEvent, MarbleState> {
  MarbleBloc() : super(MarbleState.initial()) {
    on<GenerateNewQuestionEvent>(_onGenerate);
    on<MoveMarbleEvent>(_onMove);
    on<PanEndEvent>(_onPanEnd);
    on<UpdateTargetRectsEvent>(_onUpdateRects);
    on<DropMarbleToBoxEvent>(_onDrop);
    on<CheckAnswerEvent>(_onCheck);
  }

  // 🔹 Generate 9 bola (9 ÷ 3)
  void _onGenerate(GenerateNewQuestionEvent e, Emitter<MarbleState> emit) {
    const dividend = 9;
    const divisor = 3;
    final result = dividend ~/ divisor;

    // posisi bola biar kelihatan semua
    const spacing = 80.0;
    const perRow = 3;
    const startX = 40.0;
    const startY = 100.0;

    final marbles = List.generate(dividend, (i) {
      final row = i ~/ perRow;
      final col = i % perRow;
      return Marble(
        id: i,
        position: Offset(startX + col * spacing, startY + row * spacing),
      );
    });

    emit(MarbleState(
      dividend: dividend,
      divisor: divisor,
      result: result,
      marbles: marbles,
      groups: {},
      boxGroups: {'Red': [], 'Yellow': [], 'Green': []},
      targetRects: {},
      isCorrect: null,
    ));
  }

  // 🔹 Gerak & magnet antar bola
  void _onMove(MoveMarbleEvent e, Emitter<MarbleState> emit) {
    final marbles = [...state.marbles];
    final movedIndex = marbles.indexWhere((m) => m.id == e.id);
    if (movedIndex == -1) return;

    final moved = marbles[movedIndex];
    final groupId = moved.groupId;

    if (groupId != null) {
      for (int i = 0; i < marbles.length; i++) {
        if (marbles[i].groupId == groupId) {
          marbles[i] =
              marbles[i].copyWith(position: marbles[i].position + e.offset);
        }
      }
    } else {
      marbles[movedIndex] =
          moved.copyWith(position: moved.position + e.offset);

      const mergeDist = 45.0;
      const radius = 22.0;
      final group = <Marble>[marbles[movedIndex]];
      final toMerge = <int>{movedIndex};

      bool merged = true;
      while (merged) {
        merged = false;
        for (int i = 0; i < marbles.length; i++) {
          if (toMerge.contains(i)) continue;
          for (final idx in toMerge) {
            final dist = (marbles[i].position - marbles[idx].position).distance;
            if (dist < mergeDist) {
              group.add(marbles[i]);
              toMerge.add(i);
              merged = true;
              break;
            }
          }
        }
      }

      if (group.length > 1) {
        final newGroupId = 'g${DateTime.now().millisecondsSinceEpoch}';
        final center = _centerOf(group);
        final angleStep = 2 * pi / group.length;

        for (int i = 0; i < group.length; i++) {
          final m = group[i];
          final idx = marbles.indexWhere((x) => x.id == m.id);
          marbles[idx] = m.copyWith(
            groupId: newGroupId,
            position: Offset(
              center.dx + radius * cos(i * angleStep),
              center.dy + radius * sin(i * angleStep),
            ),
          );
        }
      }
    }

    emit(state.copyWith(marbles: marbles));
  }

  // 🔹 Simpan posisi target boxes (Rect)
  void _onUpdateRects(UpdateTargetRectsEvent e, Emitter<MarbleState> emit) {
    emit(state.copyWith(targetRects: e.rects));
  }

  // 🔹 Saat user lepas bola → cek apakah di dalam kotak
  void _onPanEnd(PanEndEvent e, Emitter<MarbleState> emit) {
    final marbles = state.marbles;
    final idx = marbles.indexWhere((m) => m.id == e.id);
    if (idx == -1) return;

    final center = marbles[idx].position + const Offset(22.5, 22.5);

    for (final entry in state.targetRects.entries) {
      final label = entry.key;
      final rect = entry.value;
      if (rect.contains(center)) {
        _onDrop(
          DropMarbleToBoxEvent(
            id: e.id,
            label: label,
            color: _colorFor(label),
          ),
          emit,
        );
        return;
      }
    }
  }

  // 🔹 Warna berdasarkan label
  Color _colorFor(String label) {
    switch (label) {
      case 'Red':
        return const Color(0xFFE57373);
      case 'Yellow':
        return const Color(0xFFFFD54F);
      case 'Green':
        return const Color(0xFF81C784);
      default:
        return const Color(0xFF673AB7);
    }
  }

  // 🔹 Update warna & kelompok kotak
  void _onDrop(DropMarbleToBoxEvent e, Emitter<MarbleState> emit) {
  final marbles = [...state.marbles];

  // cari bola utama
  final idx = marbles.indexWhere((m) => m.id == e.id);
  if (idx == -1) return;

  final mainMarble = marbles[idx];
  final groupId = mainMarble.groupId;

  // 🔹 buat list semua bola yang akan diproses
  final affected = <int>[];

  if (groupId != null) {
    // ambil semua bola dalam grup
    affected.addAll(
        marbles.where((m) => m.groupId == groupId).map((m) => m.id));
  } else {
    affected.add(e.id);
  }

  // 🔹 ubah warna bola-bola yang termasuk dalam grup
  for (final id in affected) {
    final i = marbles.indexWhere((m) => m.id == id);
    if (i != -1) {
      marbles[i] = marbles[i].copyWith(color: e.color);
    }
  }

  // 🔹 update daftar boxGroups (semua anggota dihitung)
  final updatedGroups = Map<String, List<int>>.from(state.boxGroups);
  for (final key in updatedGroups.keys) {
    updatedGroups[key] = List<int>.from(updatedGroups[key]!);
    for (final id in affected) {
      updatedGroups[key]!.remove(id);
    }
  }
  for (final id in affected) {
    updatedGroups[e.label]!.add(id);
  }

  emit(state.copyWith(marbles: marbles, boxGroups: updatedGroups));
}

  // 🔹 Hitung titik tengah grup magnet
  Offset _centerOf(List<Marble> group) {
    double sumX = 0, sumY = 0;
    for (final m in group) {
      sumX += m.position.dx;
      sumY += m.position.dy;
    }
    return Offset(sumX / group.length, sumY / group.length);
  }

  // 🔹 Check Answer
  void _onCheck(CheckAnswerEvent e, Emitter<MarbleState> emit) {
    bool correct = true;
    for (final entry in state.boxGroups.entries) {
      if (entry.value.length != state.result) {
        correct = false;
        break;
      }
    }
    emit(state.copyWith(isCorrect: correct));
  }
}
