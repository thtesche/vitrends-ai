import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/pages/vitrends_dashboard_page.dart';
import '../../presentation/pages/placeholder_section_page.dart';
import '../../presentation/widgets/main_shell.dart';
import '../../presentation/pages/details/cardio_details_page.dart';
import '../../presentation/pages/details/sleep_details_page.dart';
import '../../presentation/pages/details/nutrition_details_page.dart';
import '../../presentation/pages/details/weight_details_page.dart';
import '../../presentation/pages/settings_page.dart';
import '../../presentation/pages/food_scanner_page.dart';
import '../../presentation/pages/favorites_page.dart';
import '../../presentation/pages/food_list_page.dart';
import '../../presentation/pages/food_section_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Bottom-Navigation: Start / Essen / Kardio / Schlaf
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(shell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const ViTrendsDashboardPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/essen',
              builder: (context, state) => const FoodSectionPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/kardio',
              builder: (context, state) => const PlaceholderSectionPage(
                icon: Icons.favorite,
                label: 'Kardio',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/schlaf',
              builder: (context, state) => const PlaceholderSectionPage(
                icon: Icons.bedtime,
                label: 'Schlaf',
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/cardio',
      builder: (context, state) => const CardioDetailsPage(),
    ),
    GoRoute(
      path: '/sleep',
      builder: (context, state) => const SleepDetailsPage(),
    ),
    GoRoute(
      path: '/nutrition',
      builder: (context, state) => const NutritionDetailsPage(),
    ),
    GoRoute(
      path: '/body',
      builder: (context, state) => const WeightDetailsPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/food-scanner',
      builder: (context, state) {
        if (state.extra is Map<String, dynamic>) {
          final data = state.extra as Map<String, dynamic>;
          return FoodScannerPage(
            imagePath: data['imagePath'] as String?,
            pendingScanId: data['pendingScanId'] as int?,
            createdAt: data['createdAt'] as DateTime?,
          );
        }
        final imagePath = state.extra as String?;
        return FoodScannerPage(imagePath: imagePath);
      },
    ),
    GoRoute(
      path: '/favorites',
      builder: (context, state) => const FavoritesPage(),
    ),
    GoRoute(
      path: '/food-list',
      builder: (context, state) => const FoodListPage(),
    ),
  ],
);
