import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../main_tab_screen.dart';
import '../../widgets/custom_button.dart';
import '../../utils/constants.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _goalWeightController = TextEditingController();
  final _heightController = TextEditingController();
  final _budgetController = TextEditingController();
  
  String _gender = 'Male';
  String _activityLevel = 'Moderate';
  bool _isVeg = true;
  bool _isLoading = false;

  void _register() async {
    if (_nameController.text.isEmpty || _ageController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/users/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text,
          'age': int.tryParse(_ageController.text) ?? 25,
          'gender': _gender,
          'height': double.tryParse(_heightController.text) ?? 170.0,
          'currentWeight': double.tryParse(_weightController.text) ?? 70.0,
          'goalWeight': double.tryParse(_goalWeightController.text) ?? 70.0,
          'activityLevel': _activityLevel,
          'dietaryPreference': _isVeg ? 'veg' : 'nonVeg',
          'dailyBudget': double.tryParse(_budgetController.text) ?? 300.0,
        }),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final userData = Provider.of<UserDataProvider>(context, listen: false);
        
        userData.champId = data['champId'];
        userData.secretKey = data['secretKey'];
        userData.loadFromApi(data);
        
        if (mounted) {
          _showCredentialsDialog(data['champId'], data['secretKey']);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration failed')));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showCredentialsDialog(String champId, String secretKey) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Welcome Champ!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please SAVE these credentials to login next time:'),
            const SizedBox(height: 16),
            Text('Champ ID: $champId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.greenAccent)),
            const SizedBox(height: 8),
            Text('Secret Key: $secretKey', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orangeAccent)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainTabScreen()));
            },
            child: const Text('I saved them, Let\'s Go!'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            TextField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _gender,
              items: ['Male', 'Female'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _gender = v!),
              decoration: const InputDecoration(labelText: 'Gender'),
            ),
            const SizedBox(height: 12),
            TextField(controller: _heightController, decoration: const InputDecoration(labelText: 'Height (cm)'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: _weightController, decoration: const InputDecoration(labelText: 'Current Weight (kg)'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            TextField(controller: _goalWeightController, decoration: const InputDecoration(labelText: 'Goal Weight (kg)'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _activityLevel,
              items: ['Light', 'Moderate', 'Active'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _activityLevel = v!),
              decoration: const InputDecoration(labelText: 'Activity Level'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Vegetarian?'),
              value: _isVeg,
              onChanged: (v) => setState(() => _isVeg = v),
            ),
            const SizedBox(height: 12),
            TextField(controller: _budgetController, decoration: const InputDecoration(labelText: 'Daily Budget (₹)'), keyboardType: TextInputType.number),
            const SizedBox(height: 24),
            _isLoading ? const CircularProgressIndicator() : CustomButton(text: 'Register', onPressed: _register),
          ],
        ),
      ),
    );
  }
}
