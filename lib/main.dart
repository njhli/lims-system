import 'package:flutter/material.dart';
import 'login.dart';
import 'column.dart';
import 'register.dart';

void main() {
  runApp(const InstrumentManagementApp());
}

class InstrumentManagementApp extends StatelessWidget {
  const InstrumentManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Instrument Management App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: false,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/main': (context) => const ColumnPage(),
      },
    );
  }
}