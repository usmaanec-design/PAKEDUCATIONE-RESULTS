import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pak_education_result/data/questions.dart';
import 'package:pak_education_result/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('boards asset loads 29 boards with honest labels', () async {
    final boards = await loadBoards();
    expect(boards.length, 29);
    final rwp = boards.firstWhere((b) => b.name.contains('Rawalpindi'));
    expect(rwp.papersLabel, 'Past Papers');
    final peshawar = boards.firstWhere((b) => b.name.contains('Peshawar'));
    expect(peshawar.papersLabel, 'Model Papers');
    final biek = boards.firstWhere((b) => b.name.contains('BIEK'));
    expect(biek.isBlocked, isTrue);
    final sukkur = boards.firstWhere((b) => b.name.contains('Sukkur'));
    expect(sukkur.isDown, isTrue);
  });

  test('question bank has at least 30 solved questions', () {
    expect(questionBank.length, greaterThanOrEqualTo(30));
    expect(questionBank.every((q) => q.solution.isNotEmpty), isTrue);
  });

  testWidgets('home screen shows app name and boards', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      await tester.pumpWidget(const PakEducationApp());
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();
    expect(find.text('Pak Education & Result'), findsWidgets);
    expect(find.textContaining('All Pakistan Boards'), findsOneWidget);
    expect(find.text('BISE Lahore'), findsWidgets);
  });

  testWidgets('solve screen reveals a solution', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: SolveScreen(subject: 'Mathematics', classLevel: 10)));
    await tester.pumpAndSettle();
    expect(find.text('View Solution'), findsWidgets);
    await tester.tap(find.text('View Solution').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('x = 2'), findsWidgets);
  });
}
