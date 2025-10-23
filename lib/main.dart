import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math/logic/bloc/marble_bloc.dart';
import 'package:flutter_math/pages/marble_game_page.dart';
import 'package:flutter_math/theme/app_theme.dart';

void main() {
  runApp(const MarbleApp());
}

class MarbleApp extends StatelessWidget {
  const MarbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MarbleBloc()..add(GenerateNewQuestionEvent()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Marble Grouping Game',
        theme: AppTheme.lightTheme,
        home: const MarbleGamePage(),
      ),
    );
  }
}
