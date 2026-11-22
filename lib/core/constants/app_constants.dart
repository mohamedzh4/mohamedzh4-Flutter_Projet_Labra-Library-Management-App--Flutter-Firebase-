class AppConstants {
  // App Info
  static const String appName = 'Labra';
  static const String tagline = 'A smart, simple library companion';
  static const String version = '1.0.0';
  static const String buildNumber = '1';

  // Manager access code, injected at build time (never commit it):
  //   flutter run --dart-define=MANAGER_ACCESS_CODE=your-code
  // Empty by default, which disables manager sign-up.
  static const String managerAccessCode =
      String.fromEnvironment('MANAGER_ACCESS_CODE');

  // Privacy Policy URL
  static const String privacyPolicyUrl = 'https://labra-app.web.app/privacy-policy.html';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String booksCollection = 'books';
  static const String categoriesCollection = 'categories';
  static const String borrowsCollection = 'borrows';
  static const String commentsCollection = 'comments';
  static const String likesCollection = 'likes';
  static const String notificationsCollection = 'notifications';

  // Shared Preferences Keys
  static const String prefsThemeMode = 'theme_mode';
  static const String prefsOnboardingComplete = 'onboarding_complete';
  static const String prefsUserRole = 'user_role';

  // Pagination
  static const int booksPerPage = 15;
  static const int commentsPerPage = 20;

  // Borrow duration in days
  static const int defaultBorrowDays = 14;
  static const int maxBorrowDays = 30;

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration staggerDelay = Duration(milliseconds: 50);

  // Asset paths
  static const String logoPath = 'assets/icons/labra_logo.svg';
  static const String emptyStatePath = 'assets/animations/empty_state.json';
  static const String noResultsPath = 'assets/animations/no_results.json';
  static const String onboarding1 = 'assets/images/onboarding_1.svg';
  static const String onboarding2 = 'assets/images/onboarding_2.svg';
  static const String onboarding3 = 'assets/images/onboarding_3.svg';
}