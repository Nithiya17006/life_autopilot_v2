import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String category;

  const CategoryCard({
    super.key,
    required this.title,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.insights,
        ),
        title: Text(title),
        subtitle: Text(category),
      ),
    );
  }
}