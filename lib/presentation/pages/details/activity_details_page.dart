import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:vitrends_ai/l10n/app_localizations.dart';

class ActivityDetailsPage extends StatelessWidget {
  const ActivityDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.activityDetails),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(child: Text('Activity Details Page Placeholder')),
    );
  }
}
