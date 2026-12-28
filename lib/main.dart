import 'package:flutter/material.dart';

void main() {
  runApp(const GameTrackerApp());
}

class GameTrackerApp extends StatelessWidget {
  const GameTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Grind',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const GameTrackerHome(),
    );
  }
}

class GameSession {
  final String game;
  final int minutes;

  GameSession({required this.game, required this.minutes});
}

class GameTrackerHome extends StatefulWidget {
  const GameTrackerHome({super.key});

  @override
  State<GameTrackerHome> createState() => _GameTrackerHomeState();
}

class _GameTrackerHomeState extends State<GameTrackerHome> {
  final TextEditingController _gameController =
      TextEditingController(text: 'Valorant');
  final TextEditingController _minutesController =
      TextEditingController(text: '45');
  final List<GameSession> _sessions = [];

  void _addSession() {
    final gameName = _gameController.text.trim();
    final mins = int.tryParse(_minutesController.text.trim()) ?? 0;
    if (gameName.isEmpty || mins <= 0) {
      return;
    }
    setState(() {
      _sessions.insert(0, GameSession(game: gameName, minutes: mins));
    });
  }

  @override
  void dispose() {
    _gameController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSessions = _sessions.length;
    final totalMinutes =
        _sessions.fold<int>(0, (sum, item) => sum + item.minutes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Tracker MVP'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          '$totalSessions',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                        const Text('Sessions'),
                      ],
                    ),
                    Column(
                      children: [
                        Text(
                          '$totalMinutes min',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        const Text('Total Time'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _gameController,
              decoration: const InputDecoration(
                labelText: 'Game Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _minutesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minutes Played',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _addSession,
              icon: const Icon(Icons.add),
              label: const Text('Log Session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recent Sessions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _sessions.isEmpty
                  ? const Center(
                      child: Text('No sessions logged yet. Add one above.'),
                    )
                  : ListView.builder(
                      itemCount: _sessions.length,
                      itemBuilder: (context, index) {
                        final session = _sessions[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.sports_esports,
                              color: Colors.indigo,
                            ),
                            title: Text(session.game),
                            subtitle: Text('${session.minutes} minutes'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}