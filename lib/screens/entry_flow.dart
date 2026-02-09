import 'package:flutter/material.dart';
import 'package:campus_life/screens/splash_screen.dart';
import 'package:campus_life/screens/entry_screen.dart';

class EntryFlow extends StatefulWidget {
  const EntryFlow({super.key});

  @override
  State<EntryFlow> createState() => _EntryFlowState();
}

class _EntryFlowState extends State<EntryFlow> {
  bool _showEntry = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _showEntry = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _showEntry ? const EntryScreen() : const SplashScreen();
  }
}
