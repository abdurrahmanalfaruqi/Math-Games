import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/core/constants/app_colors.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';
import 'package:flutter_math/pages/marble_game_page.dart';

void main() {
  runApp(const MarbleApp());
}

class MarbleApp extends StatelessWidget {
  const MarbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MarbleBloc()..add(GenerateNewQuestionEvent()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Marble Grouping Game',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
        ),
        home: const MarbleGamePage(),
      ),
    );
  }
}
