import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth.service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: Colors.blue.shade600,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_box, size: 80, color: Colors.blue),
                const Text("Inscription", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Text("Créez un nouveau compte"),
                const SizedBox(height: 24),
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Nom complet", prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email), border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Mot de passe", prefixIcon: Icon(Icons.lock), border: OutlineInputBorder())),
                const SizedBox(height: 24),
                authService.isLoading 
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        onPressed: () async {
                          final error = await authService.signUp(_emailController.text, _passwordController.text, _nameController.text);
                          if (error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text("S'inscrire", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Déjà un compte ? Connectez-vous")) 
              ],
            ),
          ),
        ),
      ),
    );
  }
}