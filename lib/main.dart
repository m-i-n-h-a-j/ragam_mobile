import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/library/providers/excluded_folders_provider.dart';
import 'features/onboarding/data/onboarding_repository.dart';
import 'features/onboarding/providers/onboarding_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read the persisted onboarding state once, up front. Handing it to the
  // providers as a synchronous seed lets the router pick the first route
  // without a loading frame or a redirect bounce.
  final OnboardingRepository repository = OnboardingRepository(
    SharedPreferencesAsync(),
  );
  final bool isOnboardingComplete = await repository.isComplete();
  final Set<String> excludedFolders = await repository.readExcludedFolders();

  runApp(
    ProviderScope(
      overrides: [
        onboardingCompleteSeedProvider.overrideWithValue(isOnboardingComplete),
        excludedFoldersSeedProvider.overrideWithValue(excludedFolders),
      ],
      child: const RagamApp(),
    ),
  );
}
