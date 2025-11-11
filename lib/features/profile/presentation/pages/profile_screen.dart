import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tandakita/features/authentication/presentation/viewmodel/login_viewmodel.dart';
import 'package:tandakita/features/authentication/presentation/pages/login_screen.dart';
import 'package:tandakita/features/language_learning/presentation/pages/language_selection_screen.dart';
import 'package:tandakita/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:tandakita/features/profile/presentation/viewmodel/profile_viewmodel.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<ProfileViewModel>();
    User? user = vm.user;

    // Jika user null, redirect ke LoginScreen
    if (user == null) {
      Future.microtask(() {
        if (!context.mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider(
              create: (_) => LoginViewModel(),
              child: LoginScreen(),
            ),
          ),
        );
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // User info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: user.photoURL != null
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: user.photoURL == null
                            ? const Icon(Icons.person, size: 30)
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        user.displayName ?? "No Name",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      // Navigate ke EditProfilePage & tunggu hasil user terbaru
                      final updatedUser = await Navigator.push<User?>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfilePage(),
                        ),
                      );

                      // Jika user diperbarui, rebuild UI
                      if (updatedUser != null) {
                        setState(() {
                          user = updatedUser;
                        });
                      }
                    },
                    child: const Text(
                      "Edit Profile",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Email
              Row(
                children: [
                  const Icon(Icons.email),
                  const SizedBox(width: 8),
                  Text(user?.email ?? "No Email"),
                ],
              ),
              const SizedBox(height: 16),

              // Language (dummy)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.language),
                      SizedBox(width: 8),
                      Text(l10n.languageSelection == "Pilih Bahasa"
                          ? l10n.indonesian
                          : l10n.english),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push<User?>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LanguageSelectionScreen(),
                        ),
                      );
                    },
                    child: Text(
                      l10n.languageSelection,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Logout button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: vm.isLoading
                      ? null
                      : () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Logout"),
                              content:
                                  const Text("Apakah Anda yakin ingin Logout?"),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Batal"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(
                                    "Logout",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await vm.logout();
                            if (!context.mounted) return;

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LoginScreen(),
                              ),
                            );
                          }
                        },
                  icon: vm.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.logout),
                  label: vm.isLoading
                      ? const Text("Logging out...")
                      : const Text("Logout"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
