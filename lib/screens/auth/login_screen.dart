import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../main_tab_screen.dart';
import 'registration_screen.dart';
import '../../widgets/custom_button.dart';
import '../../utils/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _champIdController = TextEditingController();
  final _secretKeyController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    if (_champIdController.text.isEmpty || _secretKeyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter Champ ID and Secret Key')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'champId': _champIdController.text.trim(),
          'secretKey': _secretKeyController.text.trim(),
        }),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final userData = Provider.of<UserDataProvider>(context, listen: false);
        
        userData.champId = data['champId'];
        userData.secretKey = data['secretKey'];
        userData.loadFromApi(data);
        
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainTabScreen()));
        }
      } else {
        final err = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err['message'] ?? 'Login failed')));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.fitness_center, size: 80, color: Colors.greenAccent),
              const SizedBox(height: 24),
              const Text('Welcome Back, Champ!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _champIdController,
                decoration: const InputDecoration(labelText: 'Champ ID', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _secretKeyController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Secret Key', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(text: 'Login', onPressed: _login),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrationScreen()));
                },
                child: const Text('New here? Create a Champ Profile'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
