import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GameTrackerApp());
}

class GameTrackerApp extends StatelessWidget {
  const GameTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Grind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const GameTrackerHome(),
    );
  }
}

class GameSession {
  final String id;
  final String game;
  final int minutes;

  const GameSession({
    required this.id,
    required this.game,
    required this.minutes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'game': game,
        'minutes': minutes,
      };

  factory GameSession.fromJson(Map<String, dynamic> json) => GameSession(
        id: json['id']?.toString() ?? '',
        game: json['game']?.toString() ?? 'Unknown',
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      );
}

class GameTrackerHome extends StatefulWidget {
  const GameTrackerHome({super.key});

  @override
  State<GameTrackerHome> createState() => _GameTrackerHomeState();
}

class _GameTrackerHomeState extends State<GameTrackerHome> {
  static const String _storageKey = 'game_sessions_v1';

  final TextEditingController _gameController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();

  List<GameSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  @override
  void dispose() {
    _gameController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  int get _totalMinutes =>
      _sessions.fold<int>(0, (sum, item) => sum + item.minutes);

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    List<GameSession> loaded = [];
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => GameSession.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        loaded = [];
      }
    }

    if (!mounted) return;
    setState(() {
      _sessions = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_sessions.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> _addSession() async {
    final game = _gameController.text.trim();
    final minutes = int.tryParse(_minutesController.text.trim());

    if (game.isEmpty || minutes == null || minutes <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Game name aur valid minutes daalo.')),
      );
      return;
    }

    final session = GameSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      game: game,
      minutes: minutes,
    );

    setState(() {
      _sessions.insert(0, session);
    });
    await _saveSessions();

    _gameController.clear();
    _minutesController.clear();
  }

  Future<void> _deleteSession(int index) async {
    final removed = _sessions[index];
    setState(() {
      _sessions.removeAt(index);
    });
    await _saveSessions();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${removed.game} delete ho gaya.')),
    );
  }

  Future<void> _confirmResetAll() async {
    if (_sessions.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all sessions?'),
        content: const Text(
          'Saare saved sessions aur total time permanently delete ho jayenge.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _sessions.clear();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saara data reset ho gaya.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Tracker MVP'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Reset all',
            onPressed: _sessions.isEmpty ? null : _confirmResetAll,
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                '${_sessions.length}',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const Text('Sessions'),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '$_totalMinutes min',
                                style: Theme.of(context).textTheme.headlineMedium,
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
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _addSession,
                      icon: const Icon(Icons.add),
                      label: const Text('Log Session'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Recent Sessions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _sessions.isEmpty
                        ? const Center(
                            child: Text('Abhi koi session logged nahi hai.'),
                          )
                        : ListView.builder(
                            itemCount: _sessions.length,
                            itemBuilder: (context, index) {
                              final item = _sessions[index];
                              return Card(
                                child: ListTile(
                                  leading: const Icon(Icons.sports_esports),
                                  title: Text(item.game),
                                  subtitle: Text('${item.minutes} minutes'),
                                  trailing: IconButton(
                                    tooltip: 'Delete session',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteSession(index),
                                  ),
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