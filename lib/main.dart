import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_page.dart';
import 'app/main_scaffold.dart';
import 'screens/onboarding_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  static final navigatorKey = GlobalKey<NavigatorState>();

  Future<Widget> _getStartPage() async {
    final prefs = await SharedPreferences.getInstance();
    final onboarded = prefs.getBool('onboarded') ?? false;

    // Nếu chưa onboarding thì show OnboardingPage
    if (!onboarded) {
      return OnboardingPage1(
        onFinish: () async {
          await prefs.setBool('onboarded', true);
          navigatorKey.currentState!.pushReplacement(
            MaterialPageRoute(builder: (_) => LoginPage()),
          );
        },
      );
    }

    // Nếu đã onboarding, kiểm tra đăng nhập
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return MainScaffold();
    } else {
      return LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Comic Book',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FutureBuilder<Widget>(
        future: _getStartPage(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!;
        },
      ),
      routes: {
        'login': (context) => LoginPage(),
        'main': (context) => MainScaffold(),
      },
    );
  }
}
