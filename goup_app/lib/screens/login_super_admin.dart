import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LoginSuperAdmin extends StatefulWidget {
  @override
  _LoginSuperAdminState createState() => _LoginSuperAdminState();
}

class _LoginSuperAdminState extends State<LoginSuperAdmin> {

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  login() async {

    var response = await ApiService.loginSuperAdmin(
      email.text,
      password.text
    );

    print(response);

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text("Super Admin Login")),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: email,
              decoration: InputDecoration(
                labelText: "Email"
              ),
            ),

            TextField(
              controller: password,
              decoration: InputDecoration(
                labelText: "Password"
              ),
              obscureText: true,
            ),

            SizedBox(height:20),

            ElevatedButton(
              onPressed: login,
              child: Text("Login"),
            )

          ],
        ),
      ),
    );
  }
}