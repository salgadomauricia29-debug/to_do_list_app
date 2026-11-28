import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database/database_helper.dart';
import 'models/user_account.dart';
import 'screens/auth_page.dart';
import 'screens/todo_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Para sa Windows lang
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // TEST: burahin ang dalawang linyang ito pagkatapos
  await DatabaseHelper.instance.insertTask('Study');
  debugPrint( DatabaseHelper.instance.getTasks().toString());

  runApp(const MyTodoApp());
}

class MyTodoApp extends StatefulWidget {
  const MyTodoApp({super.key});

  @override
  State<MyTodoApp> createState() => _MyTodoAppState();
}

class _MyTodoAppState extends State<MyTodoApp> {
  bool isDark = false;

  // Accounts are kept in memory only (they reset when the app restarts)
  final List<UserAccount> accounts = [];
  UserAccount? currentUser;

  // Returns an error message, or null when sign up worked
  String? signUp(String name, String email, String password) {
    final cleanEmail = email.trim().toLowerCase();

    if (accounts.any((account) => account.email == cleanEmail)) {
      return 'An account with this email already exists.';
    }

    final account = UserAccount(
      name: name.trim(),
      email: cleanEmail,
      password: password,
    );

    setState(() {
      accounts.add(account);
      currentUser = account;
    });
    return null;
  }

  // Returns an error message, or null when log in worked
  String? logIn(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();

    for (final account in accounts) {
      if (account.email == cleanEmail && account.password == password) {
        setState(() => currentUser = account);
        return null;
      }
    }
    return 'Incorrect email or password.';
  }

  void logOut() {
    setState(() => currentUser = null);
  }

  void deleteAccount() {
    setState(() {
      accounts.remove(currentUser);
      currentUser = null;
    });
  }

  ThemeData buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF7F96),
        brightness: brightness,
      ),
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF1A171C)
          : const Color(0xFFFFE6E8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = currentUser;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To-Do List System',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: user == null
          ? AuthPage(onLogIn: logIn, onSignUp: signUp)
          : TodoHomePage(
              user: user,
              isDark: isDark,
              onThemeChanged: (value) => setState(() => isDark = value),
              onLogOut: logOut,
              onDeleteAccount: deleteAccount,
            ),
    );
  }
}