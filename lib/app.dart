import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'screens/auth/language_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/buyer/buyer_shell.dart';
import 'screens/farmer/farmer_shell.dart';
import 'state/app_state.dart';

class FarmlinkApp extends StatelessWidget {
  const FarmlinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final Widget home;
    if (state.lang == null) {
      home = const LanguageScreen(firstRun: true);
    } else if (state.user == null) {
      home = const LoginScreen();
    } else if (state.user!.isFarmer) {
      home = const FarmerShell();
    } else {
      home = const BuyerShell();
    }
    return MaterialApp(
      title: 'Farmlink',
      debugShowCheckedModeBanner: false,
      theme: FL.theme(),
      // Keyed by user and language so that switching either rebuilds every screen.
      home: KeyedSubtree(
        key: ValueKey('${state.user?.id}-${state.lang}'),
        child: home,
      ),
    );
  }
}
