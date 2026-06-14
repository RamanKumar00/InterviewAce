import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/profile_provider.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://qqaqjkicsndoouuxtlwr.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFxYXFqa2ljc25kb291dXh0bHdyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA5NjU5MzEsImV4cCI6MjA5NjU0MTkzMX0.knkwNCW1fws7ddkzI0aAZ2rtJ46Yfke_RyYSqLe79O0',
  );

  Animate.restartOnHotReload = true;

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ProfileProvider>(
          create: (context) => ProfileProvider(context.read<AuthProvider>()),
          update: (context, auth, previous) => ProfileProvider(auth),
        ),
      ],
      child: const InterviewAceApp(),
    ),
  );
}

class InterviewAceApp extends StatelessWidget {
  const InterviewAceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InterviewAce — AI Interview Prep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
