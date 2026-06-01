import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/user_data_provider.dart';
import '../../widgets/custom_button.dart';
import '../../utils/pdf_generator.dart';
import '../../utils/constants.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late TextEditingController _weightController;
  late TextEditingController _goalWeightController;
  late TextEditingController _budgetController;
  late String _culture;

  List<dynamic> _analyticsData = [];
  bool _isLoadingAnalytics = true;

  @override
  void initState() {
    super.initState();
    final userData = Provider.of<UserDataProvider>(context, listen: false);
    _weightController = TextEditingController(text: userData.currentWeight.toString());
    _goalWeightController = TextEditingController(text: userData.goalWeight.toString());
    _budgetController = TextEditingController(text: userData.dailyBudget.toString());
    _culture = userData.currentCulture;
    
    _fetchAnalytics(userData.champId);
  }

  Future<void> _fetchAnalytics(String? champId) async {
    if (champId == null) {
      setState(() => _isLoadingAnalytics = false);
      return;
    }
    try {
      final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/api/users/analytics/$champId'));
      if (response.statusCode == 200) {
        setState(() {
          _analyticsData = jsonDecode(response.body);
          _isLoadingAnalytics = false;
        });
      }
    } catch (e) {
      setState(() => _isLoadingAnalytics = false);
      debugPrint('Failed to load analytics: $e');
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _goalWeightController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _updateProfile() {
    final userData = Provider.of<UserDataProvider>(context, listen: false);
    final weight = double.tryParse(_weightController.text) ?? userData.currentWeight;
    final goalWeight = double.tryParse(_goalWeightController.text) ?? userData.goalWeight;
    final budget = double.tryParse(_budgetController.text) ?? userData.dailyBudget;

    userData.generatePlan(
      weight: weight,
      goalWeightParam: goalWeight,
      height: userData.currentHeight,
      age: userData.currentAge,
      gender: userData.currentGender,
      activityLevel: userData.currentActivityLevel,
      budget: budget,
      culture: _culture,
      isVeg: userData.isVegMode,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated & Diet Plan Regenerated!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    decoration: InputDecoration(
                      labelText: 'Current Weight (kg)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _goalWeightController,
                    decoration: InputDecoration(
                      labelText: 'Goal Weight (kg)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _budgetController,
              decoration: InputDecoration(
                labelText: 'Daily Budget (₹)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _culture,
              decoration: InputDecoration(
                labelText: 'Food Culture',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['Indian', 'British', 'American', 'Mediterranean', 'Universal']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _culture = val!;
                });
              },
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Save & Regenerate Plan',
              onPressed: _updateProfile,
            ),
          ],
        ),
      ),
    );
  }
}
