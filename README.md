# Pak Education & Result

English Flutter app for Matric (9-10) and Inter (11-12) students of all
Pakistan education boards: past papers, model papers, official results
opened inside the app, and solved practice questions with listen (TTS).

> This app is not an official app of any education board. Papers and
> results are provided by the respective board websites.

## What is included

- 29 boards from `assets/boards.json` (verified 2026-12-12): official site,
  result URL, papers URL, papers type. Search + province filter, favorites
  and recent boards (shared_preferences).
- Board cards use generated monogram crest badges, NOT official logos.
  Official logos are government board marks: get written permission from
  each board first, then swap `BoardBadge` in `lib/main.dart` for an Image.
- BIEK Karachi links are disabled in-app: its site showed injected spam
  content when checked. BISE Sukkur is kept but marked "site currently down".
- Honest labels: "Past Papers" only where the board publishes past papers
  (Rawalpindi, Multan, Gujranwala, FBISE, Quetta); "Model Papers" where only
  model/sample papers exist; otherwise "not on official site".
- Result / papers / website open in an in-app WebView (Android), with
  loading bar and open-in-browser fallback. PDFs download from board pages.
- Study flow: Class 9-12 -> subjects -> board papers + Solve Questions.
- Solve mode: 30 built-in solved questions (Math, Physics, Chemistry,
  Biology, English, class 9-10), View Solution, Listen (flutter_tts),
  Report wrong solution (stored locally).
- AI solutions architecture: `lib/services/ai_solution_service.dart` +
  `lib/config.dart`. Disabled until you set `aiSolutionEndpoint` to your
  Firebase Cloud Function. The function should generate a solution once,
  cache it in Firestore keyed by questionId, and return `{solution: "..."}`.
  Daily limit for new generations is in config; cached solutions are free.
  The AI key must stay in Cloud Functions, never in the app.
- AdMob: placeholder only (`AdsService`, IDs empty in config). Add
  `google_mobile_ads`, your AdMob app ID in AndroidManifest, and unit IDs.
- Firebase: not bundled. Run `flutterfire configure` with your own Firebase
  project for Auth/Firestore/Functions/FCM when ready.
- No roll numbers or personal results are stored anywhere.

## Run

```
flutter pub get
flutter run            # Android device/emulator
flutter test
flutter build appbundle --release   # for Play Store (needs signing, below)
```

## Play Store publishing checklist

1. Create your upload keystore and configure signing in
   `android/app/build.gradle` (keep the keystore private, never commit it).
2. Set a unique applicationId if needed (currently com.maan.pak_education_result).
3. Privacy policy URL (required): state no roll numbers/personal data are
   collected; favorites/reports stay on device; ads/AI data use if enabled.
4. Store listing must include the disclaimer above and must not imply the
   app is official or endorsed by any board. Avoid board logos in listing
   graphics without permission.
5. Data safety form: declare only what enabled services actually collect
   (AdMob/Firebase change this).
6. Re-verify every board link in a real browser before release, especially
   Rawalpindi, Sahiwal, DG Khan, Sukkur and BIEK Karachi.
7. Test result pages during result season load; boards' sites can be slow.
8. Target audience: if you declare under-18 users, Families policy applies
   (ads must be family-safe, no personalised ads). Consider 13+ / not
   designed for children, and check current policy before submitting.
