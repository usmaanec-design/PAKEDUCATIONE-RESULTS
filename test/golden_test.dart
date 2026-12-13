import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pak_education_result/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  const base =
      '/home/hatch/workspace/tools/flutter/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto')
    ..addFont(File('$base/Roboto-Regular.ttf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)))
    ..addFont(File('$base/Roboto-Bold.ttf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)))
    ..addFont(File('$base/Roboto-Medium.ttf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(File('$base/MaterialIcons-Regular.otf')
        .readAsBytes()
        .then((b) => ByteData.sublistView(b)));
  await icons.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  Future<void> shoot(WidgetTester tester, Widget home, String name) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0B5D3B),
              primary: const Color(0xFF0B5D3B),
              secondary: const Color(0xFFF2A900)),
          scaffoldBackgroundColor: const Color(0xFFF4F7F4),
          appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0B5D3B),
              foregroundColor: Colors.white),
        ),
        home: home,
      ));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('golden home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await shoot(tester, const HomeScreen(), 'home');
  });

  testWidgets('golden board detail', (tester) async {
    final boards = await tester.runAsync(loadBoards);
    final b = boards!.firstWhere((b) => b.name.contains('Rawalpindi'));
    await shoot(tester, BoardDetailScreen(board: b), 'detail');
  });

  testWidgets('golden solve', (tester) async {
    await shoot(
        tester,
        const SolveScreen(subject: 'Mathematics', classLevel: 10),
        'solve');
  });
}
