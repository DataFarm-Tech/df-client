import 'package:datafarm/services/data/data_classes.dart';
import 'package:flutter/material.dart';

class PaddockView extends StatefulWidget {
  final Paddock paddock;
  const PaddockView({super.key, required this.paddock});

  @override
  State<PaddockView> createState() => _PaddockViewState();
}

class _PaddockViewState extends State<PaddockView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.paddock.paddockName),
      ),
    );
  }
}
