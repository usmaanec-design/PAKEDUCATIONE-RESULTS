import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../widgets/app_logo_circle.dart';

const _green = Color(0xFF0B5D3B);
const _deepGreen = Color(0xFF01411C);
const _amber = Color(0xFFF2A900);

const _devWebsite = 'https://usmanmehboobportfolio.web.app/';
const _devWhatsApp = '+966503763410';
const _devWhatsAppUrl = 'https://wa.me/966503763410';
const _devEmail = 'itsusmanmehboob@gmail.com';

class AppSettingsController {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);
  static final ValueNotifier<double> ttsRate = ValueNotifier(0.45);
  static bool hasSeenWelcome = false;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('dark_mode') ?? false;
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    ttsRate.value = (prefs.getDouble('tts_rate') ?? 0.45).clamp(0.25, 0.85);
    hasSeenWelcome = prefs.getBool('has_seen_welcome') ?? false;
  }

  static Future<void> setHasSeenWelcome(bool seen) async {
    hasSeenWelcome = seen;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_welcome', seen);
  }

  static Future<void> setDarkMode(bool dark) async {
    themeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', dark);
  }

  static Future<void> setTtsRate(double rate) async {
    ttsRate.value = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('tts_rate', rate);
  }
}

class SettingsScreen extends StatelessWidget {
  final VoidCallback? onDataCleared;
  final VoidCallback? onReplayWelcome;
  const SettingsScreen({super.key, this.onDataCleared, this.onReplayWelcome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Compact App Brand Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_deepGreen, _green, Color(0xFF147A53)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(children: [
              AppLogoCircle(size: 58, borderWidth: 2.2, showShadow: true),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConfig.appName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Version 1.0.0 • All Pakistan Boards',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ]),
          ),

          const SizedBox(height: 18),

          // Clean clickable Setting Rows (open dedicated pages on tap)
          _SettingsRowCard(
            icon: Icons.tune_rounded,
            iconBg: const Color(0xFFEAF5EE),
            iconColor: _green,
            title: 'Appearance & Voice',
            subtitle: 'Dark mode theme & voice listen (TTS) speed',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const _AppearanceSettingsScreen()),
            ),
          ),
          const SizedBox(height: 10),

          _SettingsRowCard(
            icon: Icons.storage_rounded,
            iconBg: const Color(0xFFFFF6E0),
            iconColor: const Color(0xFFB87B00),
            title: 'Saved Data & Welcome Tour',
            subtitle: 'Manage favorite boards, history & app intro',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _SavedDataSettingsScreen(
                  onDataCleared: onDataCleared,
                  onReplayWelcome: onReplayWelcome,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          _SettingsRowCard(
            icon: Icons.groups_rounded,
            iconBg: const Color(0xFFE6F4FA),
            iconColor: const Color(0xFF0E6BA8),
            title: 'Developers & Contact Us',
            subtitle: 'Zeeshan Mehboob, Ayesha Mehboob • WhatsApp, Email & Web',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const DevelopersContactScreen()),
            ),
          ),
          const SizedBox(height: 10),

          _SettingsRowCard(
            icon: Icons.privacy_tip_outlined,
            iconBg: const Color(0xFFEAF5EE),
            iconColor: _green,
            title: 'Privacy Policy',
            subtitle: 'How your privacy and local data are protected',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
          const SizedBox(height: 10),

          _SettingsRowCard(
            icon: Icons.gavel_outlined,
            iconBg: const Color(0xFFF3ECF8),
            iconColor: const Color(0xFF6A3FA0),
            title: 'Terms & Conditions',
            subtitle: 'Usage terms, disclaimer & official board sources',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsConditionsScreen()),
            ),
          ),

          const SizedBox(height: 22),
          const Text(
            'Disclaimer: This app is not an official app of any education board. '
            'Papers, announcements and results are provided by the respective official board websites.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _SettingsRowCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRowCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? iconColor.withValues(alpha: 0.22) : iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _AppearanceSettingsScreen extends StatelessWidget {
  const _AppearanceSettingsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance & Voice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              ValueListenableBuilder<ThemeMode>(
                valueListenable: AppSettingsController.themeMode,
                builder: (_, mode, __) => SwitchListTile(
                  secondary: Icon(
                    mode == ThemeMode.dark
                        ? Icons.dark_mode
                        : Icons.light_mode,
                    color: _green,
                  ),
                  title: const Text('Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle:
                      const Text('Comfortable night reading for students'),
                  value: mode == ThemeMode.dark,
                  onChanged: AppSettingsController.setDarkMode,
                ),
              ),
              const Divider(height: 1),
              ValueListenableBuilder<double>(
                valueListenable: AppSettingsController.ttsRate,
                builder: (_, rate, __) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.record_voice_over,
                            color: _green, size: 22),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Voice Listen Speed (TTS)',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                        Text('${(rate * 2).toStringAsFixed(1)}x',
                            style: const TextStyle(
                                color: _green, fontWeight: FontWeight.bold)),
                      ]),
                      Slider(
                        value: rate,
                        min: 0.25,
                        max: 0.85,
                        divisions: 6,
                        activeColor: _green,
                        onChanged: AppSettingsController.setTtsRate,
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SavedDataSettingsScreen extends StatefulWidget {
  final VoidCallback? onDataCleared;
  final VoidCallback? onReplayWelcome;
  const _SavedDataSettingsScreen({this.onDataCleared, this.onReplayWelcome});

  @override
  State<_SavedDataSettingsScreen> createState() =>
      _SavedDataSettingsScreenState();
}

class _SavedDataSettingsScreenState extends State<_SavedDataSettingsScreen> {
  int _favCount = 0;
  int _recentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favCount = (prefs.getStringList('favorites') ?? []).length;
      _recentCount = (prefs.getStringList('recent') ?? []).length;
    });
  }

  Future<void> _clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('favorites');
    await _loadCounts();
    widget.onDataCleared?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved favorite boards cleared.')),
      );
    }
  }

  Future<void> _clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent');
    await _loadCounts();
    widget.onDataCleared?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recently viewed boards cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Data & Tour')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.bookmark, color: _amber),
                title: const Text('Clear Favorite Boards'),
                subtitle: Text('$_favCount saved board(s)'),
                trailing: TextButton(
                  onPressed: _favCount == 0 ? null : _clearFavorites,
                  child: const Text('Clear'),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.history, color: _green),
                title: const Text('Clear Recently Viewed'),
                subtitle: Text('$_recentCount recent board(s)'),
                trailing: TextButton(
                  onPressed: _recentCount == 0 ? null : _clearRecent,
                  child: const Text('Clear'),
                ),
              ),
              if (widget.onReplayWelcome != null) ...[
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.waving_hand_outlined, color: _green),
                  title: const Text('Replay Welcome Tour'),
                  subtitle: const Text('View the animated intro & drag demo'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: widget.onReplayWelcome,
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

class DevelopersContactScreen extends StatelessWidget {
  const DevelopersContactScreen({super.key});

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Developers & Contact Us')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_deepGreen, _green, Color(0xFF157F56)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(children: [
              AppLogoCircle(size: 52, borderWidth: 2),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Our Young Developers',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Built with dedication for Matric & Inter students across Pakistan.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // Zeeshan Mehboob Profile Card
          _DeveloperProfileCard(
            name: 'Zeeshan Mehboob',
            roleBadge: 'Lead Student Developer • Class 9 (Computer Science)',
            photoAsset: 'assets/logos/ZEESHAN.jpeg',
            badgeColor: _green,
            bio:
                'He played a major role in developing this app. He is a dedicated '
                '9th Class Computer Science student with a strong passion for '
                'coding, problem-solving, and building modern educational tools '
                'that help Pakistani students easily access board results and past papers.',
            highlights: const [
              'Major Role in App Development',
              '9th Class — Computer Science',
              'Tech & Coding Enthusiast',
            ],
            isDark: isDark,
          ),

          const SizedBox(height: 14),

          // Ayesha Mehboob Profile Card
          _DeveloperProfileCard(
            name: 'Ayesha Mehboob',
            roleBadge: 'Co-Developer • Class 9 (Biology)',
            photoAsset: 'assets/logos/AYESHA.jpeg',
            badgeColor: const Color(0xFF0E6BA8),
            bio:
                'She is a very intelligent and hardworking 9th Class student with '
                'Biology as her major subject. She contributed creative ideas, '
                'academic insight, and student-focused guidance to make this app '
                'clear, helpful, and inspiring for Matric and Inter learners.',
            highlights: const [
              '9th Class — Major Subject: Biology',
              'Brilliant & Dedicated Student',
              'Educational Content & UX Ideas',
            ],
            isDark: isDark,
          ),

          const SizedBox(height: 18),

          // Contact Us Card
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.support_agent_rounded, color: _green, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Contact Us',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    'Have feedback, suggestions, or want to get in touch?',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white60 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Clickable Contact Icon Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: _QuickContactButton(
                          icon: Icons.chat_rounded,
                          label: 'WhatsApp',
                          color: const Color(0xFF25D366),
                          onTap: () => _openExternal(_devWhatsAppUrl),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickContactButton(
                          icon: Icons.email_rounded,
                          label: 'Email',
                          color: const Color(0xFFD93025),
                          onTap: () => _openExternal('mailto:$_devEmail'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickContactButton(
                          icon: Icons.language_rounded,
                          label: 'Website',
                          color: _green,
                          onTap: () => _openExternal(_devWebsite),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 4),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF25D366),
                      child: Icon(Icons.chat, color: Colors.white, size: 20),
                    ),
                    title: const Text('WhatsApp',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text(_devWhatsApp),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openExternal(_devWhatsAppUrl),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEFEA),
                      child: Icon(Icons.email_outlined,
                          color: Color(0xFFD93025), size: 20),
                    ),
                    title: const Text('Email',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text(_devEmail),
                    trailing: const Icon(Icons.send_outlined, size: 18),
                    onTap: () => _openExternal('mailto:$_devEmail'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEAF5EE),
                      child: Icon(Icons.language, color: _green, size: 20),
                    ),
                    title: const Text('Portfolio Website',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text(_devWebsite),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => _openExternal(_devWebsite),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DeveloperProfileCard extends StatelessWidget {
  final String name;
  final String roleBadge;
  final String photoAsset;
  final Color badgeColor;
  final String bio;
  final List<String> highlights;
  final bool isDark;

  const _DeveloperProfileCard({
    required this.name,
    required this.roleBadge,
    required this.photoAsset,
    required this.badgeColor,
    required this.bio,
    required this.highlights,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.5,
      shadowColor: _deepGreen.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: badgeColor.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Full-circle portrait with gold & emerald ring
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [_amber, badgeColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: badgeColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 52,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Image.asset(
                    photoAsset,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.person, size: 52, color: badgeColor),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                roleBadge,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              bio,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.48,
                color: isDark ? Colors.white70 : Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final h in highlights)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF2F7F4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      h,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : _deepGreen,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickContactButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Privacy Policy',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Last updated: December 2026',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          SizedBox(height: 16),
          _PolicySection(
            title: '1. Information We Do Not Collect',
            body:
                'Pak Education & Result does NOT collect, store, or transmit your '
                'roll numbers, exam results, CNIC/B-Form numbers, name, or any '
                'personal identity details. All result lookups happen directly on '
                'the official Pakistan education board websites.',
          ),
          _PolicySection(
            title: '2. Local Device Storage',
            body:
                'Your favorite boards, recently viewed boards, theme preference '
                '(Light/Dark mode), TTS speed, and any reported question feedback '
                'are stored locally on your own device using SharedPreferences. '
                'You can clear this data anytime from Settings.',
          ),
          _PolicySection(
            title: '3. Third-Party Board Websites',
            body:
                'When you open a board result, past paper, or official notice page, '
                'you are interacting directly with that education board\'s official '
                'website. Their own privacy policies and server practices apply.',
          ),
          _PolicySection(
            title: '4. Children & Student Safety',
            body:
                'This app is built for Matric (9–10) and Inter (11–12) students '
                'and does not require account registration or personal profiles.',
          ),
          _PolicySection(
            title: '5. Contact Us',
            body:
                'If you have any questions about this Privacy Policy, please '
                'contact the developers:\n'
                '• Email: $_devEmail\n'
                '• WhatsApp: $_devWhatsApp\n'
                '• Website: $_devWebsite',
          ),
        ],
      ),
    );
  }
}

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Conditions')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Terms & Conditions',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Last updated: December 2026',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
          SizedBox(height: 16),
          _PolicySection(
            title: '1. Unofficial Educational Helper',
            body:
                'Pak Education & Result is an independent educational utility app '
                'developed by Zeeshan Mehboob and Ayesha Mehboob. It is NOT '
                'affiliated with, endorsed by, or an official app of any BISE, '
                'FBISE, KIU, or AKU-EB education board.',
          ),
          _PolicySection(
            title: '2. Accuracy of Results & Papers',
            body:
                'All exam results, date sheets, notifications, and past/model '
                'papers are loaded from their respective official board websites. '
                'We are not responsible for board website downtime, delays, or '
                'changes made by education boards.',
          ),
          _PolicySection(
            title: '3. Study Solutions',
            body:
                'Solved practice questions inside the app are provided for '
                'learning and exam preparation only. Students should always verify '
                'answers with textbooks and teachers.',
          ),
          _PolicySection(
            title: '4. Intellectual Property',
            body:
                'Board names, emblems, and official papers belong to their '
                'respective Pakistani education boards and are referenced solely '
                'to help students identify and access official resources.',
          ),
          _PolicySection(
            title: '5. Contact & Feedback',
            body:
                'For corrections, takedown requests, or support:\n'
                '• Email: $_devEmail\n'
                '• WhatsApp: $_devWhatsApp\n'
                '• Website: $_devWebsite',
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;
  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: _green)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
