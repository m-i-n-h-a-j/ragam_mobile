import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/onboarding/presentation/pages/excluded_folders_page.dart';
import '../../features/onboarding/presentation/pages/permission_page.dart';
import '../../features/onboarding/providers/onboarding_providers.dart';
import 'routes.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (BuildContext context, GoRouterState state) =>
            const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingPermission,
        name: AppRoutes.onboardingPermissionName,
        builder: (BuildContext context, GoRouterState state) =>
            const PermissionPage(),
      ),
      GoRoute(
        path: AppRoutes.onboardingFolders,
        name: AppRoutes.onboardingFoldersName,
        builder: (BuildContext context, GoRouterState state) =>
            const ExcludedFoldersPage(),
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      // Read, not watch: the redirect runs on every navigation and re-reads
      // this anyway, so rebuilding the router would only churn the navigator.
      final bool isComplete = ref.read(onboardingCompleteProvider);
      final bool isOnboarding = state.matchedLocation.startsWith(
        AppRoutes.onboardingPrefix,
      );

      if (!isComplete && !isOnboarding) {
        return AppRoutes.onboardingPermission;
      }
      if (isComplete && isOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },
  );

  ref.onDispose(router.dispose);
  return router;
}, name: 'appRouter');
