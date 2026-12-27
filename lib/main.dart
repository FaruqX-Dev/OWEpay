import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:owe_pay/core/theme/app_theme.dart';
import 'package:owe_pay/features/auth/presentation/auth_gate.dart';
import 'package:owe_pay/firebase_options.dart';

Future<void> main() async {
  DevicePreview.enable(enabled: kDebugMode);
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: OwePayApp()));
}

class OwePayApp extends StatelessWidget {
  const OwePayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OWEpay',
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
