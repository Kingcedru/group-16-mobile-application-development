import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: StudyPlannerPage(),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final int value;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    // Expanded makes the 3 cards share the Row width evenly
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class StudyPlannerPage extends StatefulWidget {
  const StudyPlannerPage({super.key});

  @override
  State<StudyPlannerPage> createState() => _StudyPlannerPageState();
}

class _StudyPlannerPageState extends State<StudyPlannerPage> {
  final List<Map<String, dynamic>> goals = [
    {'subject': 'Mathematics', 'hours': 4, 'done': false},
    {'subject': 'Flutter', 'hours': 6, 'done': false},
    {'subject': 'Databases', 'hours': 3, 'done': false},
  ];

  // fold sums hours starting from 0
  int get totalHours => goals.fold(
        0,
        (sum, goal) => sum + (goal['hours'] as int),
      );

  int get completedGoals => goals.where((goal) => goal['done'] == true).length;

  int get remainingGoals => goals.length - completedGoals;

  void toggleGoal(int index) {
    setState(() {
      goals[index]['done'] = !(goals[index]['done'] as bool);
    });
  }

  void deleteGoal(int index) {
    setState(() {
      goals.removeAt(index);
    });
  }

  void addSampleGoal() {
    setState(() {
      goals.add({
        'subject': 'Operating Systems',
        'hours': 3,
        'done': false,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatCard(label: 'Total hours', value: totalHours),
                StatCard(label: 'Completed', value: completedGoals),
                StatCard(label: 'Remaining', value: remainingGoals),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'My Goals',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: goals.isEmpty
                  ? const Center(
                      child: Text('No goals yet. Tap + to add one.'),
                    )
                  : ListView.builder(
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final bool isDone = goal['done'] as bool;

                        return Card(
                          child: ListTile(
                            onTap: () => toggleGoal(index),
                            leading: Checkbox(
                              value: isDone,
                              onChanged: (_) => toggleGoal(index),
                            ),
                            title: Text(
                              goal['subject'] as String,
                              style: TextStyle(
                                // strike through completed goals
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text('${goal['hours']} hours'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteGoal(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addSampleGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}