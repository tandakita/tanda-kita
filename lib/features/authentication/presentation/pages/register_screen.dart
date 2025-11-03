import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/authentication/presentation/viewmodel/register_viewmodel.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegisterViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Register",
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
                  obscureText: vm.obscurePassword,
                  decoration: InputDecoration(
                    hintText: "Password",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(vm.obscurePassword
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: vm.confirmPasswordController,
                  obscureText: vm.obscureConfirmPassword,
                  decoration: InputDecoration(
                    hintText: "Confirm Password",
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(vm.obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: vm.toggleConfirmPassword,
                    ),
                  ),
                  validator: (v) {
                    if (v != vm.passwordController.text) {
                      return "Password doesn't match";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final success = await vm.register();

                    if (!context.mounted) return; // ✅ pastikan widget masih ada

                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Register berhasil! Silakan login."),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(vm.errorMessage ?? "Register failed"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: const Color(0xFF1A2E47),
                  ),
                  child: vm.isLoading
                      ? const CircularProgressIndicator()
                      : const Text("Register",
                          style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Already have account? Login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
