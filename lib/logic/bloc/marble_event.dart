part of 'marble_bloc.dart';

@immutable
abstract class MarbleEvent {}

/// 🔄 Generate soal baru
class GenerateNewQuestionEvent extends MarbleEvent {}

/// 🟣 Geser bola (drag)
class MoveMarbleEvent extends MarbleEvent {
  final int id;
  final Offset offset;
  MoveMarbleEvent(this.id, this.offset);
}

/// 📍 Saat drag selesai (cek apakah dalam kotak)
class PanEndEvent extends MarbleEvent {
  final int id;
  PanEndEvent(this.id);
}

/// 🧱 Update posisi & ukuran target box (untuk deteksi drop)
class UpdateTargetRectsEvent extends MarbleEvent {
  final Map<String, Rect> rects;
  UpdateTargetRectsEvent(this.rects);
}

/// 🎯 Drop bola ke dalam kotak tertentu
class DropMarbleToBoxEvent extends MarbleEvent {
  final int id;
  final String label;
  final Color color;
  DropMarbleToBoxEvent({
    required this.id,
    required this.label,
    required this.color,
  });
}

/// ✅ Check Answer (apakah pembagian benar)
class CheckAnswerEvent extends MarbleEvent {}
