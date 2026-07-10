import 'package:flutter/material.dart';

import '../models/task.dart';

class UpcomingCard extends StatelessWidget {
  final List<Task> tasks;

  const UpcomingCard({
    super.key,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {

    if (tasks.isEmpty) {
      return const SizedBox();
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              "Upcoming",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...tasks.take(5).map(
              (task) {
                return ListTile(

                  contentPadding:
                      EdgeInsets.zero,

                  leading: const Icon(
                    Icons.schedule,
                  ),

                  title: Text(
                    task.title,
                  ),

                  subtitle: Text(
                    TimeOfDay.fromDateTime(
                            task.startDateTime)
                        .format(context),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}