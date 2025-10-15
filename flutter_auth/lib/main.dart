import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Web Login',
      home: LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String _message = '';
  String? _token;

  Future<void> login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _message = 'Username dan password tidak boleh kosong';
        _token = null;
      });
      return;
    }

    final url = Uri.parse('http://localhost:3000/login');

    try {
      final response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        setState(() {
          _message = 'Login berhasil';
          _token = token;
        });
      } else if (response.statusCode == 401) {
        setState(() {
          _message = 'Login gagal: Username atau password salah';
          _token = null;
        });
      } else {
        setState(() {
          _message = 'Terjadi kesalahan: ${response.statusCode}';
          _token = null;
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Gagal koneksi ke server';
        _token = null;
      });
    }
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');
    setState(() {
      _token = savedToken;
      if (savedToken != null) {
        _message = 'Token berhasil dimuat dari penyimpanan';
      }
    });
  }

  @override
  void initState() {
    super.initState();
    loadToken();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login Flutter Web')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(labelText: 'Username'),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: 'Password'),
                  obscureText: true,
                ),
                SizedBox(height: 20),
                ElevatedButton(onPressed: login, child: Text('Login')),
                SizedBox(height: 20),
                Text(
                  _message,
                  style: TextStyle(
                    color: _message.contains('berhasil') ? Colors.green : Colors.red,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                if (_token != null) ...[
                  Text('Token:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  SelectableText(
                    _token!,
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
