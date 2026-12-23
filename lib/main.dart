import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(StudyNest(prefs: prefs));
}
class StudyNest extends StatelessWidget {
  final SharedPreferences prefs;
  const StudyNest({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StudyNest', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: navy), useMaterial3: true,
      appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white)),
    home: Home(prefs: prefs));
}
