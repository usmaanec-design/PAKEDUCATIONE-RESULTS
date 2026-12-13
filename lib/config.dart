/// Central configuration. Fill these in with your own accounts before release.
/// Everything is disabled/empty by default so the app works fully offline.
class AppConfig {
  static const String appName = 'Pak Education & Result';

  /// Firebase Cloud Function endpoint that generates an AI solution once and
  /// caches it in Firestore. Example:
  /// 'https://asia-south1-YOUR_PROJECT.cloudfunctions.net/generateSolution'
  /// Leave empty to keep AI solutions disabled (built-in solutions still work).
  static const String aiSolutionEndpoint = '';

  /// Daily limit for NEW AI-generated solutions per user (cached ones are free).
  static const int dailyNewSolutionLimit = 10;

  /// AdMob IDs (leave empty = ads disabled).
  static const String admobAppId = '';
  static const String admobBannerUnitId = '';
  static const String admobRewardedUnitId = '';

  static bool get aiEnabled => aiSolutionEndpoint.isNotEmpty;
  static bool get adsEnabled => admobAppId.isNotEmpty;
}
