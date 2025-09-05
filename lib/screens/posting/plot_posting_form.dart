import 'package:flutter/material.dart';

class PlotPostingForm extends StatefulWidget {
  const PlotPostingForm({super.key});

  @override
  State<PlotPostingForm> createState() => _PlotPostingFormState();
}

class _PlotPostingFormState extends State<PlotPostingForm> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Plot')),
      body: const Center(child: Text('Plot Posting Form')),
    );
  }
}
