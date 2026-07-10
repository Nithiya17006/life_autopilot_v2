import 'package:flutter/material.dart';

import '../insights/insights_service.dart';
import '../models/insight.dart';
import '../widgets/category_card.dart';
import '../widgets/insight_score_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/stat_card.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() =>
      _InsightsScreenState();
}

class _InsightsScreenState
    extends State<InsightsScreen> {

  Insight? insight;

  bool loading = true;

  @override
  void initState() {
    super.initState();

    loadInsights();
  }

  Future<void> loadInsights() async {

    final result =
        await InsightsService.generate();

    if (!mounted) return;

    setState(() {
      insight = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Insights",
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadInsights,
              child: ListView(
                padding:
                    const EdgeInsets.all(16),

                children: [

                  InsightScoreCard(
                    score:
                        insight!.productivityScore,
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [

                      Expanded(
                        child: StatCard(
                          icon:
                              Icons.check_circle,
                          color: Colors.green,
                          title:
                              "Completed",
                          value: insight!
                              .completedTasks
                              .toString(),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: StatCard(
                          icon: Icons.cancel,
                          color: Colors.red,
                          title: "Missed",
                          value: insight!
                              .missedTasks
                              .toString(),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  StatCard(
                    icon: Icons.skip_next,
                    color: Colors.orange,
                    title: "Skipped",
                    value: insight!
                        .skippedTasks
                        .toString(),
                  ),

                  const SizedBox(height: 25),

                  CategoryCard(
                    title:
                        "🏆 Most Productive Category",
                    category: insight!
                        .mostProductiveCategory,
                  ),

                  const SizedBox(height: 12),

                  CategoryCard(
                    title:
                        "⚠ Most Skipped Category",
                    category: insight!
                        .mostSkippedCategory,
                  ),

                  const SizedBox(height: 20),

                  RecommendationCard(
                    recommendation:
                        insight!
                            .aiRecommendation,
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}