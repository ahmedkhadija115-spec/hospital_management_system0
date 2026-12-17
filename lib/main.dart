import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/hospital_store.dart';
import 'firebase_options.dart';
import 'ui/auth_screen.dart';
import 'ui/hospital_shell.dart';

const _firebaseEnabled = bool.fromEnvironment(
  'USE_FIREBASE',
  defaultValue: true,
);
const _midnight = Color(0xFF122C43);
const _royal = Color(0xFF2D65C8);
const _teal = Color(0xFF159C98);
const _forest = Color(0xFF26714F);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = HospitalStore();

  if (_firebaseEnabled) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      store.enableFirebase();
      await store.restoreSession();
    } catch (error) {
      store.setStartupError(error);
    }
  }

  runApp(HospitalApp(store: store));
}

class HospitalApp extends StatelessWidget {
  const HospitalApp({super.key, required this.store});

  final HospitalStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'LumaCare | Hospital Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Arial',
          scaffoldBackgroundColor: const Color(0xFFF3F7FA),
          colorScheme: ColorScheme.fromSeed(
            seedColor: _royal,
            primary: _royal,
            secondary: _teal,
            tertiary: _forest,
            surface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            foregroundColor: _midnight,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: _royal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: .1,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF6F9FB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFDCE7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _royal, width: 1.4),
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 1,
            shadowColor: const Color(0x17122C43),
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE1EAF0)),
            ),
          ),
        ),
        home: store.startupError != null
            ? StartupErrorScreen(error: store.startupError!)
            : store.currentUser == null
            ? AuthScreen(store: store)
            : HospitalShell(store: store),
      ),
    );
  }
}

class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 52, color: _teal),
                const SizedBox(height: 18),
                Text(
                  'Could not connect to Firebase',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Check Firebase Console setup for Email/Password '
                  'Authentication and Cloud Firestore, then try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                SelectableText(
                  '$error',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
