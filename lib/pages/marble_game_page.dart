import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/core/constants/app_colors.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';
import 'package:flutter_math/pages/widgets/equation_display.dart';
import 'package:flutter_math/pages/widgets/marble_widget.dart';
import 'package:flutter_math/pages/widgets/target_box.dart';

class MarbleGamePage extends StatelessWidget {
  const MarbleGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    // 🔹 Keys untuk ambil posisi TargetBox & Pool Container
    final redKey = GlobalKey();
    final yellowKey = GlobalKey();
    final greenKey = GlobalKey();
    final poolKey = GlobalKey();

    // 🔹 Fungsi kirim posisi kotak target ke BLoC
    void _sendRects() {
      final bloc = context.read<MarbleBloc>();

      Rect? _rectOf(GlobalKey key, GlobalKey inLocalOf) {
        final box = key.currentContext?.findRenderObject() as RenderBox?;
        final localOf = inLocalOf.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || localOf == null) return null;

        final topLeftGlobal = box.localToGlobal(Offset.zero);
        final topLeftLocal = localOf.globalToLocal(topLeftGlobal);
        return topLeftLocal & box.size;
      }

      final red = _rectOf(redKey, poolKey);
      final yellow = _rectOf(yellowKey, poolKey);
      final green = _rectOf(greenKey, poolKey);

      if (red != null && yellow != null && green != null) {
        bloc.add(UpdateTargetRectsEvent({
          'Red': red,
          'Yellow': yellow,
          'Green': green,
        }));
      }
    }

    // 🔹 Jalankan sekali setelah frame pertama selesai render
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendRects());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Marble Grouping Game'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: BlocConsumer<MarbleBloc, MarbleState>(
          listener: (context, state) {
            // ✅ tampilkan hasil Benar / Salah
            if (state.isCorrect != null) {
              final correct = state.isCorrect == true;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    correct ? '✅ Jawaban Benar!' : '❌ Masih Salah, coba lagi!',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: correct ? Colors.green : Colors.red,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          builder: (context, state) {
            final bloc = context.read<MarbleBloc>();

            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // 🧮 Equation di atas
                  EquationDisplay(
                    dividend: state.dividend,
                    divisor: state.divisor,
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🎯 Target Boxes di kiri
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TargetBox(
                              key: redKey,
                              label: 'Red',
                              color: AppColors.redBox,
                              marbles: state.boxGroups['Red'] ?? [],
                              total: state.result,
                              isWrong: state.isCorrect == false,
                            ),
                            const SizedBox(height: 16),
                            TargetBox(
                              key: yellowKey,
                              label: 'Yellow',
                              color: AppColors.yellowBox,
                              marbles: state.boxGroups['Yellow'] ?? [],
                              total: state.result,
                              isWrong: state.isCorrect == false,
                            ),
                            const SizedBox(height: 16),
                            TargetBox(
                              key: greenKey,
                              label: 'Green',
                              color: AppColors.greenBox,
                              marbles: state.boxGroups['Green'] ?? [],
                              total: state.result,
                              isWrong: state.isCorrect == false,
                            ),
                          ],
                        ),

                        const SizedBox(width: 20),

                        // 🔵 Marble pool (main area)
                        Expanded(
                          child: Container(
                            key: poolKey,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (final m in state.marbles)
                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 150),
                                    curve: Curves.easeOut,
                                    left: m.position.dx,
                                    top: m.position.dy,
                                    child: MarbleWidget(
                                      id: m.id,
                                      color: m.color ?? AppColors.primaryDark,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ✅ Tombol kontrol bawah
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            bloc.add(GenerateNewQuestionEvent());
                            // Setelah generate ulang, hitung posisi target box lagi
                            WidgetsBinding.instance.addPostFrameCallback((_) => _sendRects());
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text("New Round"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => bloc.add(CheckAnswerEvent()),
                          icon: const Icon(Icons.check),
                          label: const Text("Check Answer"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
