import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'firebase_options.dart';
import 'views/auth/welcome_screen.dart';
import 'services/auth_service.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/destination_view_model.dart';
import 'viewmodels/favourite_view_model.dart';
import 'viewmodels/profile_view_model.dart';
import 'viewmodels/theme_view_model.dart';
import 'viewmodels/trip_view_model.dart';
import 'views/auth/login_screen.dart';
import 'views/home/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Offline-first: Firestore keeps a local cache so saved trips, favourites
  // and destinations stay available without internet.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const AbcTravelsApp());
}

class AbcTravelsApp extends StatelessWidget {
  const AbcTravelsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Providers live above MaterialApp so every pushed route can read them.
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (c) => AuthViewModel(c.read<AuthService>()),
        ),
        ChangeNotifierProvider<DestinationViewModel>(
          create: (c) => DestinationViewModel(c.read<AuthService>().authState),
        ),
        ChangeNotifierProvider<FavouriteViewModel>(
          create: (c) => FavouriteViewModel(c.read<AuthService>().authState),
        ),
        ChangeNotifierProvider<TripViewModel>(
          create: (c) => TripViewModel(c.read<AuthService>().authState),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (c) => ProfileViewModel(c.read<AuthService>().authState),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVm, _) {
          return StreamBuilder<User?>(
            initialData: FirebaseAuth.instance.currentUser,
            stream: context.read<AuthService>().authState,
            builder: (context, snapshot) {
              final signedIn = snapshot.data != null;
              return MaterialApp(
                title: 'ABC Travels',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                // Welcome / login / register screens are always light.
                // The light/dark choice applies once the user is signed in.
                themeMode: signedIn ? themeVm.mode : ThemeMode.light,
                home: const AuthGate(),
              );
            },
          );
        },
      ),
    );
  }
}

/// Shows the welcome/login flow or the main app depending on auth state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: context.read<AuthService>().authState,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.hasData ? const HomeShell() : const LoggedOutFlow();
      },
    );
  }
}

/// Welcome screen first, then Login after "Get Started".
class LoggedOutFlow extends StatefulWidget {
  const LoggedOutFlow({super.key});

  @override
  State<LoggedOutFlow> createState() => _LoggedOutFlowState();
}

class _LoggedOutFlowState extends State<LoggedOutFlow> {
  bool _showLogin = false;

  @override
  Widget build(BuildContext context) {
    if (_showLogin) return const LoginScreen();
    return WelcomeScreen(
      onGetStarted: () => setState(() => _showLogin = true),
    );
  }
}