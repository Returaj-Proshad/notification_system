import 'package:flutter/material.dart';

class ShowTappedDetails extends StatelessWidget {
  final String payload;
  const ShowTappedDetails({super.key, required this.payload});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Center(child: Text(payload, style: TextStyle(fontSize: 40))),
      ),
    );
  }
}
