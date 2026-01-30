import 'package:flutter/material.dart';

class RechercherPage extends StatelessWidget {
  const RechercherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("recherchez-vous"),
      ),
    );
  }
}