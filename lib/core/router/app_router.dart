import 'package:go_router/go_router.dart';

import '../../presentation/pages/vitrends_dashboard_page.dart';
import '../../presentation/pages/details/cardio_details_page.dart';
import '../../presentation/pages/details/activity_details_page.dart';
import '../../presentation/pages/details/sleep_details_page.dart';
import '../../presentation/pages/details/nutrition_details_page.dart';
import '../../presentation/pages/settings_page.dart';
import '../../presentation/pages/food_scanner_page.dart';
import '../../presentation/pages/standard_dishes_page.dart';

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
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/food-scanner',
      builder: (context, state) {
        final imagePath = state.extra as String?;
        return FoodScannerPage(imagePath: imagePath);
      },
    ),
    GoRoute(
      path: '/standard-dishes',
      builder: (context, state) => const StandardDishesPage(),
    ),
  ],
);
