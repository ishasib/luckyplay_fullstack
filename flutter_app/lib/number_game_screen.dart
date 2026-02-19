import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NumberGameScreen extends StatefulWidget {
  final String token;

  const NumberGameScreen({super.key, required this.token});

  @override
  State<NumberGameScreen> createState() => _NumberGameScreenState();
}

class _NumberGameScreenState extends State<NumberGameScreen> {
  final TextEditingController betController = TextEditingController();
  String result = "";
  int coins = 0;

  final String baseUrl = "http://127.0.0.1:8000";
  // iOS simulator uses 127.0.0.1
  // if Android emulator → 10.0.2.2

  Future<void> playGame(int number) async {
    final res = await http.post(
      Uri.parse("$baseUrl/game/number?token=${widget.token}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "bet": int.parse(betController.text),
        "number": number,
      }),
    );

    final data = jsonDecode(res.body);

    setState(() {
      result = data["message"];
      coins = data["coins"];
    });
  }

  @override
  void initState() {
    super.initState();
    getWallet();
  }

  Future<void> getWallet() async {
    final res = await http.get(
      Uri.parse("$baseUrl/wallet?token=${widget.token}"),
    );

    final data = jsonDecode(res.body);

    setState(() {
      coins = data["coins"];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Number Game")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Coins: $coins", style: const TextStyle(fontSize: 22)),

            const SizedBox(height: 20),

            TextField(
              controller: betController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter bet amount",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Text("Choose number 1-5"),

            Wrap(
              spacing: 10,
              children: List.generate(5, (index) {
                int number = index + 1;
                return ElevatedButton(
                  onPressed: () => playGame(number),
                  child: Text(number.toString()),
                );
              }),
            ),

            const SizedBox(height: 30),

            Text(result, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
