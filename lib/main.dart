import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: StudyPlannerPage());
  }
}

class StudyPlannerPage extends StatelessWidget {
  const StudyPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Welcome to the Study Planner!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text('Mathematics'),
                subtitle: Text('4 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Flutter'),
                subtitle: Text('6 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Databases'),
                subtitle: Text('3 hours'),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
