import 'package:flutter/material.dart';
import 'package:quotesapp/screens/second_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => SecondScreen()),
                  ); //context mmeans current screen locztion tels where exactlt is this widget placed in the ui hierarchy
                },
                child: Text("go to next screen"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
