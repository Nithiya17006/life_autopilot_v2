import 'package:flutter/material.dart';

class RecommendationCard extends StatelessWidget {
  final String recommendation;

  const RecommendationCard({
    super.key,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Icon(
              Icons.auto_awesome,
              color: Colors.orange,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                recommendation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}