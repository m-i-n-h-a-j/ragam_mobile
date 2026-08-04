/// Route paths and names, in one place so nothing navigates by literal.
abstract final class AppRoutes {
  static const String onboardingPrefix = '/onboarding';

  static const String home = '/';
  static const String homeName = 'home';

  static const String onboardingPermission = '$onboardingPrefix/permission';
  static const String onboardingPermissionName = 'onboardingPermission';

  static const String onboardingFolders = '$onboardingPrefix/folders';
  static const String onboardingFoldersName = 'onboardingFolders';
}
