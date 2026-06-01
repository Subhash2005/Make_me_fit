import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/user_data_provider.dart';
import '../../widgets/custom_button.dart';

class CoachTab extends StatelessWidget {
  const CoachTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Coach'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.fitness_center), text: 'Workout Plan'),
              Tab(icon: Icon(Icons.chat), text: 'Ask Coach'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _WorkoutPlanTab(),
            _CoachChatTab(),
          ],
        ),
      ),
    );
  }
}

class _WorkoutPlanTab extends StatefulWidget {
  const _WorkoutPlanTab();

  @override
  State<_WorkoutPlanTab> createState() => _WorkoutPlanTabState();
}

class _WorkoutPlanTabState extends State<_WorkoutPlanTab> {
  bool _isLoading = false;
  Map<String, dynamic>? _workoutPlan;

  void _generateWorkoutPlan() async {
    final userData = Provider.of<UserDataProvider>(context, listen: false);

    if (userData.groqApiKey == null || userData.groqApiKey!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please scan a food first to enter your Groq API Key!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final prompt = '''
You are a highly professional AI Fitness Coach. 
The user is ${userData.currentAge} years old, ${userData.currentGender}, ${userData.currentWeight}kg, 
with a goal weight of ${userData.goalWeight}kg. 
Activity level is ${userData.currentActivityLevel}.

Generate a personalized 7-Day workout plan. 
Return ONLY a valid JSON object matching exactly this structure (no markdown tags):
{
  "Monday": "Chest & Triceps: 3x12 Bench Press, 3x15 Pushdowns",
  "Tuesday": "Cardio: 30 mins running",
  "Wednesday": "Rest Day",
  "Thursday": "Back & Biceps: 3x10 Pullups, 3x12 Curls",
  "Friday": "Legs: 4x10 Squats, 3x15 Leg Press",
  "Saturday": "Shoulders & Core: 3x12 OHP, 3x20 Crunches",
  "Sunday": "Active Recovery: Yoga or light stretching"
}
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData.groqApiKey}',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "user", "content": prompt}
          ]
        }),
      );
      
      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        String jsonStr = resData['choices'][0]['message']['content'] ?? '{}';
        jsonStr = jsonStr.replaceAll('```json', '').replaceAll('```', '').trim();
        final Map<String, dynamic> data = jsonDecode(jsonStr);

        setState(() {
          _workoutPlan = data;
          _isLoading = false;
        });
      } else {
        throw Exception('API Error: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error generating plan: $e')));
      }
    }
  }

  void _elaborateWorkout(String day, String workout) async {
    final userData = Provider.of<UserDataProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Row(
          children: const [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Coach is preparing instructions...')),
          ],
        ),
      ),
    );

    try {
      final prompt = '''
You are a highly professional AI Fitness Coach.
The user's workout for $day is: "$workout".
Briefly elaborate on this workout. Explain how to perform the exercises with good form, and what muscles are targeted. Keep it concise, motivational, and easy to read. Do not use complex markdown, just simple text.
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData.groqApiKey}',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "user", "content": prompt}
          ]
        }),
      );
      
      if (!mounted) return;
      Navigator.pop(context); // close loading dialog

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        final explanation = resData['choices'][0]['message']['content'] ?? 'No explanation generated.';
        
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('$day\'s Workout Details'),
            content: SingleChildScrollView(child: Text(explanation)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it!'))
            ],
          ),
        );
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Generating personalized 7-Day Workout...'),
          ],
        ),
      );
    }

    if (_workoutPlan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sports_gymnastics, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'No Workout Plan Yet',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap the button below to generate a highly personalized 7-day schedule based on your goal weight and activity level.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Generate AI Workout Plan',
                onPressed: _generateWorkoutPlan,
              ),
            ],
          ),
        ),
      );
    }

    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          'Your Personalized 7-Day Plan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...days.map((day) {
          final workout = _workoutPlan![day] ?? 'Rest Day';
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).primaryColor,
                child: Text(day.substring(0, 1), style: const TextStyle(color: Colors.white)),
              ),
              title: Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(workout),
              trailing: const Icon(Icons.info_outline, color: Colors.grey, size: 20),
              onTap: () => _elaborateWorkout(day, workout),
            ),
          );
        }),
        const SizedBox(height: 24),
        CustomButton(
          text: 'Regenerate Plan',
          onPressed: _generateWorkoutPlan,
        ),
      ],
    );
  }
}

class _CoachChatTab extends StatefulWidget {
  const _CoachChatTab();

  @override
  State<_CoachChatTab> createState() => _CoachChatTabState();
}

class _CoachChatTabState extends State<_CoachChatTab> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final userData = Provider.of<UserDataProvider>(context, listen: false);

    if (userData.groqApiKey == null || userData.groqApiKey!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please scan a food first to enter your API Key!')),
      );
      return;
    }

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _controller.clear();
      _isLoading = true;
    });

    try {
      final prompt = '''
You are a highly motivating AI Fitness Coach. 
The user is ${userData.currentAge} years old, ${userData.currentGender}, ${userData.currentWeight}kg, 
with a goal weight of ${userData.goalWeight}kg. 
They have a daily budget of ₹${userData.dailyBudget} and prefer ${userData.currentCulture} food.
Current macros eaten today: ${userData.eatenCalories}/${userData.goalCalories} kcal.
User says: "$text"
Reply concisely, practically, and with high energy!
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${userData.groqApiKey}',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "user", "content": prompt}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final resData = jsonDecode(response.body);
        final reply = resData['choices'][0]['message']['content'] ?? 'I could not compute that. Keep pushing!';
        setState(() {
          _messages.add({'role': 'coach', 'text': reply});
          _isLoading = false;
        });
      } else {
        throw Exception('API Error: ${response.body}');
      }
    } catch (e) {
      setState(() {
        _messages.add({'role': 'coach', 'text': 'Error connecting to Coach API. Keep grinding anyway!'});
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_messages.isEmpty)
          const Expanded(
            child: Center(
              child: Text('Ask your AI Coach anything about your diet or workout!'),
            ),
          ),
        if (_messages.isNotEmpty)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Theme.of(context).primaryColor : Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg['text']!,
                      style: TextStyle(color: isUser ? Colors.white : null),
                    ),
                  ),
                );
              },
            ),
          ),
        if (_isLoading) const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Ask your coach...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Theme.of(context).primaryColor,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _sendMessage,
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}
