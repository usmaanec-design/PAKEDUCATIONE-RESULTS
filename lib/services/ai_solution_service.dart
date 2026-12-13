import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// AI solution architecture (per plan):
/// 1. A solution is generated ONCE by a Firebase Cloud Function (the AI key
///    never lives in the app) and cached in Firestore + locally.
/// 2. Later requests return the cached copy at zero AI cost.
/// 3. A daily limit applies only to NEW generations.
///
/// This service is disabled until [AppConfig.aiSolutionEndpoint] is set.
/// It never invents answers: when disabled it returns null and the UI
/// explains that AI solutions are not enabled yet.
class AiSolutionService {
  static const _cachePrefix = 'ai_solution_';
  static const _countKey = 'ai_new_count';
  static const _countDateKey = 'ai_new_count_date';

  Future<String?> cachedSolution(String questionId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_cachePrefix$questionId');
  }

  Future<int> remainingToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (prefs.getString(_countDateKey) != today) {
      return AppConfig.dailyNewSolutionLimit;
    }
    final used = prefs.getInt(_countKey) ?? 0;
    return (AppConfig.dailyNewSolutionLimit - used)
        .clamp(0, AppConfig.dailyNewSolutionLimit);
  }

  /// Returns a solution, or null when AI is disabled / limit reached / error.
  Future<String?> getOrGenerate({
    required String questionId,
    required String board,
    required int classLevel,
    required String subject,
    required String question,
  }) async {
    final cached = await cachedSolution(questionId);
    if (cached != null) return cached;
    if (!AppConfig.aiEnabled) return null;
    if (await remainingToday() <= 0) return null;

    final client = HttpClient();
    try {
      final request =
          await client.postUrl(Uri.parse(AppConfig.aiSolutionEndpoint));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'questionId': questionId,
        'board': board,
        'class': classLevel,
        'subject': subject,
        'question': question,
      }));
      final response = await request.close();
      if (response.statusCode != 200) return null;
      final body = await response.transform(utf8.decoder).join();
      final solution = (jsonDecode(body) as Map)['solution'] as String?;
      if (solution == null) return null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_cachePrefix$questionId', solution);
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final used = prefs.getString(_countDateKey) == today
          ? (prefs.getInt(_countKey) ?? 0)
          : 0;
      await prefs.setString(_countDateKey, today);
      await prefs.setInt(_countKey, used + 1);
      return solution;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }
}

/// AdMob placeholder. Add google_mobile_ads and initialise here once the
/// owner provides AdMob IDs in [AppConfig]. Disabled by default.
class AdsService {
  static bool get enabled => AppConfig.adsEnabled;
}
