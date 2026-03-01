import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../widgets/insight_card.dart';
import '../widgets/vitrends_trend_chart.dart';

class ViTrendsDashboardPage extends StatelessWidget {
  const ViTrendsDashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mock data for initial UI setup
    final mockSpots = [
      FlSpot(1, 60),
      FlSpot(2, 65),
      FlSpot(3, 62),
      FlSpot(4, 58),
      FlSpot(5, 60),
      FlSpot(6, 68),
      FlSpot(7, 65),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ViTrends AI',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Hallo, Thomas!",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Dein Gesundheits-Interpreter hat neue Insights für dich.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 32),
            const InsightCard(
              title: "Erholungstrend",
              content:
                  "Dein durchschnittlicher Ruhepuls ist diese Woche um 3% gesunken. Das deutet auf eine exzellente Erholung deines Herzkreislaufsystems hin.",
              icon: Icons.monitor_heart_outlined,
            ),
            const SizedBox(height: 16),
            ViTrendsTrendChart(
              title: "Ruhepuls (letzte 7 Tage)",
              spots: mockSpots,
            ),
            const SizedBox(height: 16),
             const InsightCard(
              title: "Aktivität",
              content:
                  "Du bist an 5 von 7 Tagen über deinem Schrittziel geblieben. Weiter so!",
              icon: Icons.directions_walk,
            ),
          ],
        ),
      ),
    );
  }
}
