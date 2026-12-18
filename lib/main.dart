import 'package:material_ui/material_ui.dart';
import 'database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.initDatabase();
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
  List<Map<String, dynamic>> goals = [];
  bool isLoading = true;

  // fold sums hours starting from 0
  int get totalHours => goals.fold(
        0,
        (sum, goal) => sum + (goal['hours'] as int),
      );

  int get completedGoals => goals.where((goal) => goal['done'] == true).length;

  int get remainingGoals => goals.length - completedGoals;

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    final savedGoals = await DatabaseHelper.instance.getGoals();
    if (!mounted) return;
    setState(() {
      goals = savedGoals;
      isLoading = false;
    });
  }

  Future<void> toggleGoal(int index) async {
    final goal = goals[index];
    final int id = goal['id'] as int;
    final bool nextDone = !(goal['done'] as bool);

    await DatabaseHelper.instance.updateGoal(id, nextDone);
    if (!mounted) return;

    setState(() {
      goals[index]['done'] = nextDone;
    });
  }

  Future<void> deleteGoal(int index) async {
    final int id = goals[index]['id'] as int;

    await DatabaseHelper.instance.deleteGoal(id);
    if (!mounted) return;

    setState(() {
      goals.removeAt(index);
    });
  }

  // await waits for AddGoalScreen; back/cancel returns null so we ignore it
  Future<void> openAddGoal() async {
    final newGoal = await Navigator.push<Map<String, Object>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGoalScreen(),
      ),
    );

    if (newGoal == null) return;

    final int id = await DatabaseHelper.instance.insertGoal(newGoal);
    if (!mounted) return;

    setState(() {
      goals.add({
        'id': id,
        'subject': newGoal['subject'],
        'hours': newGoal['hours'],
        'done': newGoal['done'],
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
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : goals.isEmpty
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
        onPressed: openAddGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();
  String? errorMessage;

  @override
  void dispose() {
    subjectController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  void saveGoal() {
    final subject = subjectController.text.trim();
    // tryParse returns null on invalid text instead of throwing
    final hours = int.tryParse(hoursController.text.trim());

    if (subject.isEmpty) {
      setState(() {
        errorMessage = 'Please enter a subject.';
      });
      return;
    }

    if (hours == null || hours <= 0) {
      setState(() {
        errorMessage = 'Hours must be a number greater than 0.';
      });
      return;
    }

    Navigator.pop(context, {
      'subject': subject,
      'hours': hours,
      'done': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Goal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Hours',
                border: OutlineInputBorder(),
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: saveGoal,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}