import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/authentication/presentation/pages/register_screen.dart';
import 'package:tandakita/features/authentication/presentation/viewmodel/login_viewmodel.dart';
import 'package:tandakita/features/authentication/presentation/viewmodel/register_viewmodel.dart';
import 'package:tandakita/features/language_learning/presentation/pages/home_screen.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Login",
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                TextFormField(
                  controller: vm.emailController,
                  decoration: const InputDecoration(
                    hintText: "Email",
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Email required";
                    if (!v.contains("@")) return "Invalid email";
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: vm.passwordController,
                  obscureText: vm.obscureText,
                  decoration: InputDecoration(
                    hintText: "Password",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(vm.obscureText
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: vm.togglePassword,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Password required";
                    if (v.length < 6) return "Min 6 chars";
                    return null;
                  },
                ),
                Row(
                  children: [
                    Checkbox(
                      value: vm.rememberMe,
                      onChanged: (v) => vm.toggleRememberMe(v ?? false),
                    ),
                    const Text("Remember me")
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: vm.isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          final success = await vm.login();

                          if (!success) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text(vm.errorMessage ?? "Login failed"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                            return;
                          }

                          if (!context.mounted) return;

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HomeScreen(),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: const Color(0xFF1A2E47),
                  ),
                  child: vm.isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Login",
                          style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: vm.isLoadGoogle
                      ? null
                      : () async {
                          await vm.signInWithGoogle();
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: const Color(0xFF1A2E47),
                  ),
                  child: vm.isLoadGoogle
                      ? const CircularProgressIndicator()
                      : const Text("Sign in with Google",
                          style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => RegisterViewModel(),
                          child: RegisterScreen(),
                        ),
                      ),
                    );
                  },
                  child: const Text("Don't have an account? Register"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
