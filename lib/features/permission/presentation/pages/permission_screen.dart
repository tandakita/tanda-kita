// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:provider/provider.dart';
// import 'package:tandakita/features/authentication/presentation/pages/login_screen.dart';
// import 'package:tandakita/features/authentication/presentation/viewmodel/login_viewmodel.dart';

// class PermissionScreen extends StatelessWidget {
//   const PermissionScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context)!;

//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const SizedBox(height: 30),
//               Text(
//                 l10n.permissionTitle,
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 80),
//               PermissionItem(
//                 icon: Icons.camera_alt_outlined,
//                 text: l10n.cameraPermission,
//               ),
//               const SizedBox(height: 40),
//               PermissionItem(
//                 icon: Icons.mic_outlined,
//                 text: l10n.microphonePermission,
//               ),
//               const Spacer(),
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 40.0),
//                 child: SizedBox(
//                   width: double.infinity,
//                   height: 56,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       // Handle permission request logic here
//                       Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => ChangeNotifierProvider(
//                             create: (_) => LoginViewModel(),
//                             child: LoginScreen(),
//                           ),
//                         ),
//                       );
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF1A3A59),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: Text(
//                       l10n.allow,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class PermissionItem extends StatelessWidget {
//   final IconData icon;
//   final String text;

//   const PermissionItem({
//     super.key,
//     required this.icon,
//     required this.text,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           width: 70,
//           height: 70,
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.black, width: 2),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Icon(icon, size: 40),
//         ),
//         const SizedBox(width: 20),
//         Expanded(
//           child: Text(
//             text,
//             style: const TextStyle(fontSize: 16),
//           ),
//         ),
//       ],
//     );
//   }
// }

class ClassName {}
