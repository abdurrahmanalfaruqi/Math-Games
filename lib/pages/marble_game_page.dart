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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Marble Grouping Game')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: BlocConsumer<MarbleBloc, MarbleState>(
            listener: (context, state) {
              if (state.isCorrect != null) {
                final message = state.isCorrect == true
                    ? '✅ Correct! Great job!'
                    : '❌ Try again! Some boxes are incorrect.';
                final color =
                    state.isCorrect == true ? Colors.green : Colors.red;

                // 🔥 tampilkan snackbar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: color,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              final bloc = context.read<MarbleBloc>();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🟣 Header
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Find the result of the division',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🧮 Equation display
                  EquationDisplay(
                    dividend: state.question.dividend,
                    divisor: state.question.divisor,
                  ),

                  // 🆕 New Round button
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                      ),
                      onPressed: () => bloc.add(GenerateNewQuestionEvent()),
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'New Round',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🟥🟨🟩 3 Target Boxes + Pool Area
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left target boxes
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TargetBox(
                              label: 'Red',
                              color: AppColors.redBox,
                              marbles: state.red,
                              total: state.question.result,
                              isWrong: state.wrongBins.contains('red'),
                              onAccept: (id) =>
                                  bloc.add(MoveMarbleEvent(id, 'red')),
                            ),
                            const SizedBox(height: 12),
                            TargetBox(
                              label: 'Yellow',
                              color: AppColors.yellowBox,
                              marbles: state.yellow,
                              total: state.question.result,
                              isWrong: state.wrongBins.contains('yellow'),
                              onAccept: (id) =>
                                  bloc.add(MoveMarbleEvent(id, 'yellow')),
                            ),
                            const SizedBox(height: 12),
                            TargetBox(
                              label: 'Green',
                              color: AppColors.greenBox,
                              marbles: state.green,
                              total: state.question.result,
                              isWrong: state.wrongBins.contains('green'),
                              onAccept: (id) =>
                                  bloc.add(MoveMarbleEvent(id, 'green')),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),

                        // Pool area (right side)
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: state.wrongBins.contains('pool')
                                    ? Colors.red
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: DragTarget<int>(
                              onWillAccept: (_) => true,
                              onAccept: (id) =>
                                  bloc.add(MoveMarbleEvent(id, 'pool')),
                              builder: (context, candidate, rejected) {
                                return GridView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.all(10),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                                  itemCount: state.pool.length,
                                  itemBuilder: (context, i) {
                                    final id = state.pool[i];
                                    return MarbleWidget(
                                      id: id,
                                      onDrag: (id) =>
                                          bloc.add(MoveMarbleEvent(id, 'pool')),
                                      color: AppColors.primaryDark,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ✅ Check Answer Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => bloc.add(CheckAnswerEvent()),
                      child: const Text(
                        'Check Answer',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
