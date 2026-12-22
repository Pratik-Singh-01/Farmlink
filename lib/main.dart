import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/firestore_repository.dart';
import 'data/local_repository.dart';
import 'data/repository.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cloud mode when Firebase is configured (`flutterfire configure`),
  // otherwise demo mode with the data kept on this device.
  FarmRepository repo;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    repo = FirestoreRepository();
  } catch (e) {
    debugPrint('Farmlink: Firebase not configured, using demo mode ($e)');
    repo = await LocalRepository.open();
  }

  final state = AppState(repo: repo);
  await state.init();
  runApp(ChangeNotifierProvider.value(value: state, child: const FarmlinkApp()));
}
