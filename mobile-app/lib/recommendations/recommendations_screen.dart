import 'package:flutter/material.dart';

import 'widgets/backend_status.dart';
import 'widgets/recommendation_controls.dart';
import 'widgets/recommendation_filters_panel.dart';
import 'widgets/recommendation_list_section.dart';
import 'widgets/recommendations_refresh_button.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        actions: const [BackendStatus(), RecommendationsRefreshButton()],
      ),
      body: const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: RecommendationControls(),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: RecommendationFiltersPanel(),
          ),
          Expanded(child: RecommendationListSection()),
        ],
      ),
    );
  }
}
