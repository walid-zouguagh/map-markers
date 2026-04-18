import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text("App Authors:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 10),
          Text("Walid Zouguagh\nwalid.zouguagh@gmail.com", textAlign: TextAlign.center),
        //   SizedBox(height: 15),
        //   Text("Jane Smith\njanesmith@example.com", textAlign: TextAlign.center),
          Divider(height: 40),
          Text("App Description:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 10),
          Text(
            "This is a sample app that demonstrates how to use Google Maps in Flutter.",
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}