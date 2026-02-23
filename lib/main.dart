import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:food_app/firebase_options.dart';
import 'package:food_app/model/user.dart';
import 'package:food_app/screen/login_page.dart';
import 'package:food_app/screen/main_screen.dart';
import 'package:food_app/screen/register_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    const MainApp(),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food App',
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginPage());
          case '/mainscreen':
            final user = settings.arguments as UserModel;
            return MaterialPageRoute(builder: (_) => MainScreen(user: user));

          case '/register':
            return MaterialPageRoute(builder: (_) => RegisterPage());
          default:
            return null;
        }
      },
    );
  }
}
