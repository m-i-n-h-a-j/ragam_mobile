/// Steps in the welcome flow, in order.
///
/// Drives the progress indicator; adding a step here updates it everywhere.
enum OnboardingStep {
  permission,
  excludedFolders;

  int get index1Based => index + 1;

  static int get count => OnboardingStep.values.length;
}
