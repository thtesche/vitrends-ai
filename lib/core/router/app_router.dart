import 'package:go_router/go_router.dart';

import '../../presentation/pages/vitrends_dashboard_page.dart';
import '../../presentation/pages/details/cardio_details_page.dart';
import '../../presentation/pages/details/activity_details_page.dart';
import '../../presentation/pages/details/sleep_details_page.dart';
import '../../presentation/pages/details/nutrition_details_page.dart';
import '../../presentation/pages/details/weight_details_page.dart';
import '../../presentation/pages/settings_page.dart';
import '../../presentation/pages/food_scanner_page.dart';
import '../../presentation/pages/favorites_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ViTrendsDashboardPage(),
    ),
    GoRoute(
      path: '/cardio',
      builder: (context, state) => const CardioDetailsPage(),
    ),
    GoRoute(
      path: '/activity',
      builder: (context, state) => const ActivityDetailsPage(),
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
  ],
);
