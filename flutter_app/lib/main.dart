import 'package:flutter/material.dart';
import 'api.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: RegisterPage());
  }
}

//////////////////////////////////////////////////////
// REGISTER PAGE
/////////////////////////////////////////////////////

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  String msg = "";

  void register() async {
    bool ok = await Api.register(userController.text, passController.text);

    if (ok) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage()));
    } else {
      setState(() {
        msg = "Register failed";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: userController,
              decoration: InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: passController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: register, child: Text("Register")),
            SizedBox(height: 10),
            Text(msg, style: TextStyle(color: Colors.red)),
            SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                );
              },
              child: Text("Already have account? Login"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// LOGIN PAGE
//////////////////////////////////////////////////////

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  String msg = "";

  void login() async {
    bool ok = await Api.login(userController.text, passController.text);

    if (ok) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage()),
      );
    } else {
      setState(() {
        msg = "Login failed";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("LuckyPlay Login")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: userController,
              decoration: InputDecoration(labelText: "Username"),
            ),
            TextField(
              controller: passController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),

            ElevatedButton(onPressed: login, child: Text("Login")),

            SizedBox(height: 10),
            Text(msg, style: TextStyle(color: Colors.red)),

            SizedBox(height: 20),

            // 🔵 REGISTER BUTTON ADDED
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RegisterPage()),
                );
              },
              child: Text("Create new account (Register)"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// HOME PAGE
//////////////////////////////////////////////////////

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int coins = 0;
  String result = "";

  final betController = TextEditingController();
  final numberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadWallet();
  }

  void loadWallet() async {
    coins = await Api.getWallet();
    setState(() {});
  }

  void logout() {
    Api.token = null;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  void playCoinFlip() async {
    final res = await Api.coinFlip(100, "head");
    result = res["message"];
    coins = res["coins"];
    setState(() {});
  }

  void playNumber() async {
    int bet = int.parse(betController.text);
    int number = int.parse(numberController.text);

    final res = await Api.numberGame(bet, number);
    result = res["message"];
    coins = res["coins"];
    setState(() {});
  }

  void playSlot() async {
    int bet = int.parse(betController.text);

    final res = await Api.slotGame(bet);
    result = res["message"] + " reels=" + res["reels"].toString();
    coins = res["coins"];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("LuckyPlay Casino"),
        actions: [IconButton(onPressed: logout, icon: Icon(Icons.logout))],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),
            Text("Coins: $coins", style: TextStyle(fontSize: 24)),

            SizedBox(height: 20),
            Text("Enter Bet"),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(
                controller: betController,
                keyboardType: TextInputType.number,
              ),
            ),

            SizedBox(height: 10),
            Text("Number (1-5 for number game)"),
            Padding(
              padding: EdgeInsets.all(10),
              child: TextField(
                controller: numberController,
                keyboardType: TextInputType.number,
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: playCoinFlip,
              child: Text("Play Coin Flip"),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: playNumber,
              child: Text("Play Number Game"),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: playSlot,
              child: Text("Play Slot Machine"),
            ),

            SizedBox(height: 30),
            Text(result, style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
