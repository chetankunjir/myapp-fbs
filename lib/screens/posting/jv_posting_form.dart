import 'package:flutter/material.dart';

class JVPostingForm extends StatefulWidget {
  const JVPostingForm({super.key});

  @override
  State<JVPostingForm> createState() => _JVPostingFormState();
}

class _JVPostingFormState extends State<JVPostingForm> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post JV Property')),
      body: const Center(child: Text('JV Property Posting Form')),
    );
  }
}
