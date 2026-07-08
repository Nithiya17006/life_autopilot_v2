import 'package:flutter/material.dart';

import '../models/task.dart';
import '../database/database_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  TimeOfDay selectedTime = TimeOfDay.now();

  int duration = 60;

  TaskPriority priority = TaskPriority.medium;

  TaskCategory category = TaskCategory.other;

  bool isFlexible = true;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future<void> saveTask() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter task title"),
        ),
      );
      return;
    }

    final start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final end = start.add(
      Duration(minutes: duration),
    );

    Task task = Task(
      title: titleController.text,
      description: descriptionController.text,
      startDateTime: start,
      endDateTime: end,
      priority: priority,
      category: category,
      isFlexible: isFlexible,
    );

    await DatabaseService.insertTask(task);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  String priorityText(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return "High";

      case TaskPriority.medium:
        return "Medium";

      case TaskPriority.low:
        return "Low";
    }
  }

  String categoryText(TaskCategory c) {
    switch (c) {
      case TaskCategory.study:
        return "Study";

      case TaskCategory.work:
        return "Work";

      case TaskCategory.fitness:
        return "Fitness";

      case TaskCategory.personal:
        return "Personal";

      case TaskCategory.shopping:
        return "Shopping";

      case TaskCategory.health:
        return "Health";

      case TaskCategory.other:
        return "Other";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Task"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Task Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Date"),
              subtitle: Text(
                "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
              ),
              onTap: pickDate,
            ),

            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text("Time"),
              subtitle: Text(
                selectedTime.format(context),
              ),
              onTap: pickTime,
            ),

            const SizedBox(height: 15),

            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Duration (minutes)",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                duration = int.tryParse(value) ?? 60;
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<TaskPriority>(
              value: priority,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Priority",
              ),
              items: TaskPriority.values.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(priorityText(e)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  priority = value!;
                });
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<TaskCategory>(
              value: category,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Category",
              ),
              items: TaskCategory.values.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(categoryText(e)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  category = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              title: const Text("Flexible Task"),
              value: isFlexible,
              onChanged: (value) {
                setState(() {
                  isFlexible = value;
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTask,
                child: const Text("Save Task"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}