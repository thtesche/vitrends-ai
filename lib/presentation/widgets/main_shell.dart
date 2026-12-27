import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:vitrends_ai/l10n/app_localizations.dart';

/// Bottom-Navigation wie bei Samsung Health: Start / Essen / Kardio / Schlaf.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.space_dashboard_outlined),
            selectedIcon: const Icon(Icons.space_dashboard),
            label: l10n.tabStart,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant),
            label: l10n.tabEssen,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: l10n.tabKardio,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bedtime_outlined),
            selectedIcon: const Icon(Icons.bedtime),
            label: l10n.tabSchlaf,
          ),
        ],
      ),
    );
  }
}
