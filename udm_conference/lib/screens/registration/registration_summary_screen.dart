import 'package:flutter/material.dart';

class RegistrationSummaryScreen extends StatelessWidget {
  final String registrationId;
  const RegistrationSummaryScreen({super.key, required this.registrationId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Resume Inscription')), body: const Center(child: Text('Resume')));
  }
}
