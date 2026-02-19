import 'dart:convert';
import 'package:http/http.dart' as http;

class Api {
  static const baseUrl = "http://127.0.0.1:8000";
  static String? token;

  // REGISTER
  static Future<bool> register(String username, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    return res.statusCode == 200;
  }

  // LOGIN
  static Future<bool> login(String username, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      token = data["access_token"];
      return true;
    }
    return false;
  }

  // WALLET
  static Future<int> getWallet() async {
    final res = await http.get(Uri.parse("$baseUrl/wallet?token=$token"));
    final data = jsonDecode(res.body);
    return data["coins"];
  }

  // COIN FLIP
  static Future<Map> coinFlip(int bet, String choice) async {
    final res = await http.post(
      Uri.parse("$baseUrl/game/coinflip?token=$token"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"bet": bet, "choice": choice}),
    );

    return jsonDecode(res.body);
  }

  // NUMBER GAME
  static Future<Map> numberGame(int bet, int number) async {
    final res = await http.post(
      Uri.parse("$baseUrl/game/number?token=$token"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"bet": bet, "number": number}),
    );

    return jsonDecode(res.body);
  }

  // SLOT
  static Future<Map> slotGame(int bet) async {
    final res = await http.post(
      Uri.parse("$baseUrl/game/slot?token=$token"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"bet": bet}),
    );

    return jsonDecode(res.body);
  }
}
