import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'config.dart';
import 'data/questions.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/ai_solution_service.dart';
import 'widgets/animated_pakistan_flag.dart';
import 'widgets/app_logo_circle.dart';
import 'widgets/web_iframe.dart';

const _green = Color(0xFF0B5D3B);
const _deepGreen = Color(0xFF01411C);
const _amber = Color(0xFFF2A900);
const _disclaimer =
    'This app is not an official app of any education board. Papers, alerts and '
    'results are provided by the respective board websites.';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettingsController.load();
  runApp(const PakEducationApp());
}

class Board {
  final String name, province, site, status, note;
  final String? resultUrl, papersUrl, papersType, logo;
  Board.fromJson(Map<String, dynamic> j)
      : name = j['name'] as String,
        province = j['province'] as String,
        site = j['site'] as String,
        status = j['status'] as String,
        note = (j['note'] ?? '') as String,
        resultUrl = j['result_url'] as String?,
        papersUrl = j['papers_url'] as String?,
        papersType = j['papers_type'] as String?,
        logo = j['logo'] as String?;

  bool get isBlocked =>
      note.toLowerCase().contains('spam') ||
      note.toLowerCase().contains('warning');
  bool get isDown => status == 'site down';

  String get papersLabel {
    final t = (papersType ?? '').toLowerCase();
    if (t.contains('past')) return 'Past Papers';
    if (t.contains('model') || t.contains('sample')) return 'Model Papers';
    return 'Papers';
  }

  String get effectiveResultUrl =>
      (resultUrl != null && resultUrl!.startsWith('http')) ? resultUrl! : site;

  String get initials {
    final words = name
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }
}

class BoardAlert {
  final String title;
  final String subtitle;
  final String tag;
  final Color tagColor;
  final Board board;
  final String targetUrl;

  const BoardAlert({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.tagColor,
    required this.board,
    required this.targetUrl,
  });
}

Future<List<Board>> loadBoards() async {
  final raw = await rootBundle.loadString('assets/boards.json');
  return (jsonDecode(raw) as List)
      .map((e) => Board.fromJson(e as Map<String, dynamic>))
      .toList();
}

class PakEducationApp extends StatelessWidget {
  const PakEducationApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppSettingsController.themeMode,
      builder: (_, mode, __) => MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: _green,
            primary: _green,
            secondary: _amber,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF2F7F4),
          appBarTheme: const AppBarTheme(
            backgroundColor: _deepGreen,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          cardTheme: const CardThemeData(
            color: Colors.white,
            surfaceTintColor: Colors.white,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: _green,
            primary: const Color(0xFF2FA876),
            secondary: _amber,
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xFF0E1713),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF082D1A),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        home: AppSettingsController.hasSeenWelcome
            ? const HomeScreen()
            : WelcomeScreen(homeBuilder: (_) => const HomeScreen()),
      ),
    );
  }
}

/// Renders the board's local official logo asset (zero CORS issues on Web)
/// with a clean icon fallback.
class SiteFavicon extends StatelessWidget {
  final String? logoAsset;
  final double size;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final bool lightBackground;

  const SiteFavicon({
    super.key,
    this.logoAsset,
    this.size = 22,
    this.fallbackIcon = Icons.language,
    this.fallbackColor = _green,
    this.lightBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final inner = (logoAsset != null && logoAsset!.isNotEmpty)
        ? ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.2),
            child: Image.asset(
              logoAsset!,
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Icon(fallbackIcon, size: size, color: fallbackColor),
            ),
          )
        : Icon(fallbackIcon, size: size, color: fallbackColor);

    if (!lightBackground) return inner;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
      ),
      child: inner,
    );
  }
}

/// Displays the board's official logo when bundled in assets/logos/,
/// falling back to a generated monogram crest badge.
class BoardBadge extends StatelessWidget {
  final Board board;
  final double size;
  const BoardBadge({super.key, required this.board, this.size = 56});

  Widget _monogramFallback() {
    final hue = (board.name.hashCode % 60).abs();
    final color =
        HSLColor.fromAHSL(1, 130 + hue.toDouble(), 0.55, 0.30).toColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [color, _green],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: _amber, width: 2),
      ),
      alignment: Alignment.center,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.menu_book, color: Colors.white, size: size * 0.34),
        Text(board.initials,
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.23)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoPath = board.logo;
    if (logoPath == null || logoPath.isEmpty) {
      return _monogramFallback();
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(color: _green.withValues(alpha: 0.22), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _deepGreen.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.18),
        child: Image.asset(
          logoPath,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _monogramFallback(),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Board> _boards = [];
  String _query = '';
  String _province = 'All';
  Set<String> _favorites = {};
  List<String> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final boards = await loadBoards();
    await _reloadPrefs();
    if (!mounted) return;
    setState(() {
      _boards = boards;
      _loading = false;
    });
    const screen = String.fromEnvironment('SCREEN');
    if (screen == 'detail' && boards.isNotEmpty) {
      final b = boards.firstWhere((b) => b.name.contains('Rawalpindi'),
          orElse: () => boards.first);
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => BoardDetailScreen(board: b)));
    } else if (screen == 'solve') {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  const SolveScreen(subject: 'Mathematics', classLevel: 10)));
    }
  }

  Future<void> _reloadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favorites = (prefs.getStringList('favorites') ?? []).toSet();
      _recent = prefs.getStringList('recent') ?? [];
    });
  }

  Future<void> _toggleFavorite(Board b) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favorites.contains(b.name)) {
        _favorites.remove(b.name);
      } else {
        _favorites.add(b.name);
      }
    });
    await prefs.setStringList('favorites', _favorites.toList());
  }

  Future<void> _openBoard(Board b) async {
    final prefs = await SharedPreferences.getInstance();
    _recent = [b.name, ..._recent.where((n) => n != b.name)].take(5).toList();
    await prefs.setStringList('recent', _recent);
    if (!mounted) return;
    setState(() {});
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => BoardDetailScreen(board: b)));
  }

  List<BoardAlert> _buildAlerts() {
    final alerts = <BoardAlert>[];
    Board? findBoard(String keyword) {
      for (final b in _boards) {
        if (b.name.toLowerCase().contains(keyword.toLowerCase())) return b;
      }
      return null;
    }

    final fbise = findBoard('FBISE');
    if (fbise != null) {
      alerts.add(BoardAlert(
        title: 'FBISE Official Results & Past Papers',
        subtitle: 'Check SSC / HSSC results & old question papers archive',
        tag: 'RESULT & PAPERS',
        tagColor: _green,
        board: fbise,
        targetUrl: fbise.effectiveResultUrl,
      ));
    }
    final rwp = findBoard('Rawalpindi');
    if (rwp != null) {
      alerts.add(BoardAlert(
        title: 'BISE Rawalpindi Results & Notices',
        subtitle: 'Open official Rawalpindi board announcements & results',
        tag: 'BOARD ALERT',
        tagColor: const Color(0xFF0E6BA8),
        board: rwp,
        targetUrl: rwp.site,
      ));
    }
    final lhr = findBoard('Lahore');
    if (lhr != null) {
      alerts.add(BoardAlert(
        title: 'BISE Lahore Official Portal',
        subtitle: 'Matric & Inter latest notifications, date sheets & results',
        tag: 'LIVE PORTAL',
        tagColor: _green,
        board: lhr,
        targetUrl: lhr.site,
      ));
    }
    final multan = findBoard('Multan');
    if (multan != null && multan.papersUrl != null) {
      alerts.add(BoardAlert(
        title: 'BISE Multan Past Papers Archive',
        subtitle: 'Official class-wise past papers available for download',
        tag: 'PAST PAPERS',
        tagColor: const Color(0xFF7B3F00),
        board: multan,
        targetUrl: multan.papersUrl!,
      ));
    }
    for (final b in _boards) {
      if (b.isDown) {
        alerts.add(BoardAlert(
          title: '${b.name} — Site Status Alert',
          subtitle: 'Website was temporarily down when last checked.',
          tag: 'SITE DOWN',
          tagColor: Colors.red.shade700,
          board: b,
          targetUrl: b.site,
        ));
      } else if (b.isBlocked) {
        alerts.add(BoardAlert(
          title: '${b.name} — Safety Notice',
          subtitle: 'External links paused due to suspicious site content.',
          tag: 'SAFETY ALERT',
          tagColor: Colors.orange.shade800,
          board: b,
          targetUrl: b.site,
        ));
      }
    }
    return alerts;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provinces = [
      'All',
      if (_favorites.isNotEmpty) 'Saved',
      ...{for (final b in _boards) b.province},
    ];
    final shown = _boards.where((b) {
      final q = _query.toLowerCase();
      final matchesProvince = _province == 'All' ||
          (_province == 'Saved' && _favorites.contains(b.name)) ||
          b.province == _province;
      return matchesProvince &&
          (q.isEmpty ||
              b.name.toLowerCase().contains(q) ||
              b.province.toLowerCase().contains(q));
    }).toList();
    final recentBoards =
        _boards.where((b) => _recent.contains(b.name)).toList();
    final alerts = _buildAlerts();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: const Row(children: [
          AppLogoCircle(size: 38, borderWidth: 2),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              AppConfig.appName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ]),
        actions: [
          IconButton(
            tooltip: 'Settings & About',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsScreen(
                  onDataCleared: _reloadPrefs,
                  onReplayWelcome: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => WelcomeScreen(
                          homeBuilder: (_) => const HomeScreen(),
                        ),
                      ),
                      (_) => false,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 900
                  ? 4
                  : width >= 600
                      ? 3
                      : 2;
              final cardAspectRatio = width < 380 ? 0.96 : 1.06;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                children: [
                  // Hero Banner with Animated Pakistani Flag & App Logo
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_deepGreen, _green, Color(0xFF157F56)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: _deepGreen.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'All Pakistan Boards',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                      height: 1.15,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Official results, past papers, board alerts & solved questions for Matric & Inter.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const AnimatedPakistanFlag(width: 78, height: 50),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 6, children: [
                          _heroPill(Icons.account_balance, '${_boards.length} Boards'),
                          _heroPill(Icons.menu_book, '${questionBank.length}+ Solved Qs'),
                          _heroPill(Icons.notifications_active, '${alerts.length} Alerts'),
                        ]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  // Search Bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search board, e.g. Rawalpindi, Lahore, FBISE',
                      prefixIcon: const Icon(Icons.search, color: _green),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => setState(() => _query = ''),
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? const Color(0xFF17261F) : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),

                  // Board Alerts Strip
                  if (alerts.isNotEmpty && _query.isEmpty) ...[
                    const SizedBox(height: 16),
                    Row(children: [
                      const Icon(Icons.campaign_rounded,
                          color: _amber, size: 20),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Board Alerts & Official Notices',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        'Tap to open',
                        style: TextStyle(
                            fontSize: 11.5,
                            color: isDark ? Colors.white54 : Colors.grey),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 102,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: alerts.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final a = alerts[i];
                          return SizedBox(
                            width: 268,
                            child: Card(
                              margin: EdgeInsets.zero,
                              elevation: 1.5,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: a.tagColor.withValues(alpha: 0.25),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  if (a.board.isBlocked) {
                                    _openBoard(a.board);
                                  } else {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => WebViewScreen(
                                          title: a.title,
                                          url: a.targetUrl,
                                          logoAsset: a.board.logo,
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(11),
                                  child: Row(children: [
                                    BoardBadge(board: a.board, size: 46),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: a.tagColor
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              a.tag,
                                              style: TextStyle(
                                                color: a.tagColor,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            a.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            a.subtitle,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? Colors.white60
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),
                  // Province & Saved Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (final p in provinces)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: p == 'Saved'
                                ? const Icon(Icons.bookmark,
                                    size: 15, color: _amber)
                                : null,
                            label: Text(p),
                            selected: _province == p,
                            selectedColor: _green.withValues(alpha: 0.18),
                            onSelected: (_) => setState(() => _province = p),
                          ),
                        ),
                    ]),
                  ),

                  if (recentBoards.isNotEmpty && _query.isEmpty) ...[
                    const SizedBox(height: 14),
                    const Text('Recently Viewed',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final b in recentBoards)
                        ActionChip(
                          avatar: SiteFavicon(
                            logoAsset: b.logo,
                            size: 18,
                            fallbackIcon: Icons.history,
                          ),
                          label: Text(b.name),
                          onPressed: () => _openBoard(b),
                        ),
                    ]),
                  ],

                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: Text(
                        'Boards (${shown.length})',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_favorites.isNotEmpty)
                      Text(
                        '${_favorites.length} saved',
                        style: const TextStyle(
                            fontSize: 12,
                            color: _amber,
                            fontWeight: FontWeight.w600),
                      ),
                  ]),
                  const SizedBox(height: 10),

                  // Tightly adjusted, polished Board Grid Cards
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: cardAspectRatio,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final b = shown[i];
                      final isFav = _favorites.contains(b.name);
                      final badgeText = b.isBlocked
                          ? 'Safety Alert'
                          : b.isDown
                              ? 'Site Down'
                              : b.papersUrl != null
                                  ? b.papersLabel
                                  : 'Results & Info';
                      final badgeColor = b.isBlocked || b.isDown
                          ? Colors.red.shade700
                          : b.papersUrl != null
                              ? _green
                              : const Color(0xFF0E6BA8);

                      return Card(
                        margin: EdgeInsets.zero,
                        elevation: 2,
                        shadowColor: _deepGreen.withValues(alpha: 0.12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: isFav
                                ? _amber.withValues(alpha: 0.6)
                                : _green.withValues(alpha: 0.10),
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _openBoard(b),
                          child: Stack(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(10, 12, 10, 10),
                                child: SizedBox.expand(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      BoardBadge(board: b, size: 58),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            b.name,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.5,
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            b.province,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.white60
                                                  : Colors.grey.shade600,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: badgeColor
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          badgeText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: badgeColor,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: IconButton(
                                  visualDensity: VisualDensity.compact,
                                  iconSize: 20,
                                  tooltip: isFav
                                      ? 'Remove from favorites'
                                      : 'Save board',
                                  icon: Icon(
                                    isFav
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: isFav ? _amber : Colors.grey,
                                  ),
                                  onPressed: () => _toggleFavorite(b),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 18),
                  const Text(
                    _disclaimer,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 11.5),
                  ),
                ],
              );
            }),
    );
  }

  Widget _heroPill(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: _amber, size: 14),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600)),
        ]),
      );
}

class BoardDetailScreen extends StatelessWidget {
  final Board board;
  const BoardDetailScreen({super.key, required this.board});

  void _open(BuildContext context, String title, String? url) {
    if (url == null || !url.startsWith('http')) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '$title is not available on the official ${board.name} website yet.')));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebViewScreen(
          title: title,
          url: url,
          logoAsset: board.logo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultUrl = board.effectiveResultUrl;
    return Scaffold(
      appBar: AppBar(title: Text(board.name)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: BoardBadge(board: board, size: 96)),
        const SizedBox(height: 12),
        Text(board.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        Text(board.province,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text('Official source: ${board.site}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 18),
        if (board.isBlocked)
          const Card(
            color: Color(0xFFFFE9E9),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                  'Links for this board are temporarily disabled because its official website showed suspicious spam content when last checked. Please verify the board website yourself before visiting.'),
            ),
          )
        else ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
            icon: SiteFavicon(
              logoAsset: board.logo,
              size: 22,
              fallbackIcon: Icons.emoji_events,
              fallbackColor: _green,
              lightBackground: true,
            ),
            label: const Text('View Official Result',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            onPressed: () => _open(context, '${board.name} Result', resultUrl),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
            icon: SiteFavicon(
              logoAsset: board.logo,
              size: 22,
              fallbackIcon: Icons.description,
              fallbackColor: _green,
              lightBackground: true,
            ),
            label: Text(board.papersUrl == null
                ? 'Papers (not on official site)'
                : board.papersLabel),
            onPressed: () => _open(
                context, '${board.name} ${board.papersLabel}', board.papersUrl),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
            icon: SiteFavicon(
              logoAsset: board.logo,
              size: 22,
              fallbackIcon: Icons.campaign,
              fallbackColor: _green,
            ),
            label: const Text('Official Website & Board Alerts'),
            onPressed: () =>
                _open(context, '${board.name} Website & Alerts', board.site),
          ),
        ],
        if (board.isDown)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text(
                'Alert: this board website was not loading when last checked. It may be temporarily down.',
                style: TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 24),
        const Text('Study by Class',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final c in [9, 10, 11, 12])
            ActionChip(
              avatar: const Icon(Icons.school, size: 18, color: _green),
              label: Text('Class $c'),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          SubjectsScreen(board: board, classLevel: c))),
            ),
        ]),
        const SizedBox(height: 24),
        const Text(_disclaimer,
            style: TextStyle(color: Colors.grey, fontSize: 12)),
      ]),
    );
  }
}

const _sscSubjects = [
  'Mathematics',
  'Physics',
  'Chemistry',
  'Biology',
  'English',
  'Urdu',
  'Islamiyat',
  'Pakistan Studies',
  'Computer Science',
  'General Science'
];
const _hsscExtra = ['Economics', 'Statistics', 'Accounting'];

class SubjectsScreen extends StatelessWidget {
  final Board board;
  final int classLevel;
  const SubjectsScreen(
      {super.key, required this.board, required this.classLevel});
  @override
  Widget build(BuildContext context) {
    final subjects = [..._sscSubjects, if (classLevel >= 11) ..._hsscExtra];
    return Scaffold(
      appBar: AppBar(title: Text('Class $classLevel Subjects')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subjects.length,
        itemBuilder: (_, i) {
          final s = subjects[i];
          final count = questionBank
              .where((q) => q.subject == s && q.classLevel == classLevel)
              .length;
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: _green,
                  child: Icon(Icons.book, color: Colors.white)),
              title: Text(s),
              subtitle: Text(count > 0
                  ? '$count solved questions in app'
                  : 'Papers from ${board.name}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => SubjectScreen(
                          board: board, classLevel: classLevel, subject: s))),
            ),
          );
        },
      ),
    );
  }
}

class SubjectScreen extends StatelessWidget {
  final Board board;
  final int classLevel;
  final String subject;
  const SubjectScreen(
      {super.key,
      required this.board,
      required this.classLevel,
      required this.subject});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$subject - Class $classLevel')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('${board.name} • Class $classLevel • $subject',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: SiteFavicon(
            logoAsset: board.logo,
            size: 20,
            fallbackIcon: Icons.description,
            fallbackColor: _green,
            lightBackground: true,
          ),
          label: Text(board.papersUrl == null
              ? 'Papers (not on official site)'
              : 'Open ${board.papersLabel}'),
          onPressed: board.papersUrl == null || board.isBlocked
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => WebViewScreen(
                            title: '${board.name} ${board.papersLabel}',
                            url: board.papersUrl!,
                            logoAsset: board.logo,
                          ))),
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.lightbulb),
          label: const Text('Solve Questions'),
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      SolveScreen(subject: subject, classLevel: classLevel))),
        ),
        const SizedBox(height: 16),
        const Text(
            'Papers open inside the app from the official board website. '
            'Use the board page to choose the year and download the PDF.'),
        const SizedBox(height: 12),
        const Text(_disclaimer,
            style: TextStyle(color: Colors.grey, fontSize: 12)),
      ]),
    );
  }
}

class SolveScreen extends StatefulWidget {
  final String subject;
  final int classLevel;
  const SolveScreen(
      {super.key, required this.subject, required this.classLevel});
  @override
  State<SolveScreen> createState() => _SolveScreenState();
}

class _SolveScreenState extends State<SolveScreen> {
  final _tts = FlutterTts();
  final _ai = AiSolutionService();
  final Set<String> _revealed = {};

  Future<void> _speak(String text) async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(AppSettingsController.ttsRate.value);
    await _tts.speak(text.replaceAll('\n', '. '));
  }

  Future<void> _report(Question q) async {
    final prefs = await SharedPreferences.getInstance();
    final reports = prefs.getStringList('solution_reports') ?? [];
    reports.add('${q.id}: ${q.question}');
    await prefs.setStringList('solution_reports', reports);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Thank you. This solution has been reported for review.')));
    }
  }

  Future<void> _askAi(Question q) async {
    final remaining = await _ai.remainingToday();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('AI Solution'),
        content: Text(AppConfig.aiEnabled
            ? 'You have $remaining new AI solutions left today. Cached solutions are always free.'
            : 'AI solutions are not enabled in this version yet. The built-in solved questions above work fully offline.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final questions = questionBank
        .where((q) =>
            q.subject == widget.subject && q.classLevel == widget.classLevel)
        .toList();
    return Scaffold(
      appBar:
          AppBar(title: Text('Solve: ${widget.subject} ${widget.classLevel}')),
      body: questions.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                    'Solved questions for this subject are coming soon. '
                    'Meanwhile, open the board papers and practice from there.',
                    textAlign: TextAlign.center),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length,
              itemBuilder: (_, i) {
                final q = questions[i];
                final shown = _revealed.contains(q.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Question ${i + 1}',
                              style: const TextStyle(
                                  color: _green, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(q.question,
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 10),
                          if (shown) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF163325)
                                      : const Color(0xFFEAF5EE),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(q.solution),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                                'Solutions are for learning. Please also verify with your teacher before the exam.',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ],
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, runSpacing: 6, children: [
                            FilledButton.icon(
                              icon: Icon(shown
                                  ? Icons.visibility_off
                                  : Icons.lightbulb),
                              label: Text(
                                  shown ? 'Hide Solution' : 'View Solution'),
                              onPressed: () => setState(() => shown
                                  ? _revealed.remove(q.id)
                                  : _revealed.add(q.id)),
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Listen'),
                              onPressed: () => _speak(shown
                                  ? '${q.question}. Solution. ${q.solution}'
                                  : q.question),
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.flag_outlined),
                              label: const Text('Report'),
                              onPressed: () => _report(q),
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.auto_awesome),
                              label: const Text('AI Solution'),
                              onPressed: () => _askAi(q),
                            ),
                          ]),
                        ]),
                  ),
                );
              },
            ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  final String title, url;
  final String? logoAsset;
  const WebViewScreen({
    super.key,
    required this.title,
    required this.url,
    this.logoAsset,
  });
  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  WebViewController? _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _loading = false;
      return;
    }
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => _loading = true),
        onPageFinished: (_) => setState(() => _loading = false),
        onWebResourceError: (_) => setState(() {
          _loading = false;
          _failed = true;
        }),
      ))
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _external() async {
    await launchUrl(Uri.parse(widget.url),
        mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final host = Uri.tryParse(widget.url)?.host ?? widget.url;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          SiteFavicon(
            logoAsset: widget.logoAsset,
            size: 20,
            fallbackColor: _green,
            lightBackground: true,
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Text(widget.title, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
              tooltip: 'Open in external browser',
              icon: const Icon(Icons.open_in_browser),
              onPressed: _external),
        ],
      ),
      body: kIsWeb
          ? Column(children: [
              Material(
                color: const Color(0xFFEAF5EE),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(children: [
                    SiteFavicon(logoAsset: widget.logoAsset, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        host,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: _green),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _external,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Open in Tab'),
                    ),
                  ]),
                ),
              ),
              Expanded(child: buildWebIframe(widget.url)),
            ])
          : _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      SiteFavicon(
                        logoAsset: widget.logoAsset,
                        size: 56,
                        lightBackground: true,
                      ),
                      const SizedBox(height: 12),
                      Text(widget.url, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Open Official Page'),
                          onPressed: _external),
                      const SizedBox(height: 8),
                      const Text(
                          'Could not load inside the app. Tap above to open in your browser.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey)),
                    ]),
                  ),
                )
              : Stack(children: [
                  WebViewWidget(controller: _controller!),
                  if (_loading) const LinearProgressIndicator(color: _amber),
                ]),
    );
  }
}
