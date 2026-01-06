
import 'package:flutter/material.dart';
import 'package:food_app/service/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  bool _isPasswordVisible = false;
  AuthService authService = AuthService();
  String error_mess = "";
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  Future<void> _login() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      error_mess = "";
    });

    try {
      final user = await authService.login(email.text.trim(),password.text.trim());

      if (user!= null) {
        Navigator.pushReplacementNamed(
          context,
          '/mainscreen',
          arguments: user,
        );
      } else {
        setState(() {
          password.clear();
          _isPasswordVisible = false;
        });
      }
    } catch (e) {
      setState(() {
        error_mess = "Wrong email or password! Please try again.";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: myBody(),
    );
  }

  Widget myBody(){
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [
          Colors.blue,
          const Color.fromARGB(255, 109, 250, 255)
        ])
      ),
      child: Center(
        child: loginForm(),
      ),
    );
  }

  Widget loginForm(){
    final screenWidth = MediaQuery.of(context).size.width;
    return Container(
      width: screenWidth * 0.85 > 350 ? 350 : screenWidth * 0.85,
      height: screenWidth * 1.25,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
          color: Colors.black26,
          blurRadius: 10,
          offset: Offset(0, 4)
        )]
      ),
      child: Form(
        key: _formKey, 
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Sign in to your', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),),
            Text('Account', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),),
            SizedBox(height: 7,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Dont have an account? ', style: TextStyle(fontSize: 15),),
                TextButton(onPressed: (){
                  Navigator.pushNamed(context, '/register');
                }, child: Text('Sign up', style: TextStyle(fontSize: 15, color: Colors.blue),))
              ],
            ),
            SizedBox(height: 20,),
            TextFormField(
              controller: email,
              decoration: InputDecoration(
                label: Text('Email'),
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder()
              ),
              validator: (value) {
                if (value == null || value.isEmpty){
                  return 'Please enter your email!';
                }
                return null;
              },
            ),
            SizedBox(height: 30,),
            TextFormField(
              controller: password,
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                label: Text('Password'),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: IconButton(onPressed: (){
                  setState(() { 
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                }, icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off))  ,
                
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty){
                  return 'Please enter your password!';
                } else if (value.length < 6){
                  return 'The password must have at least 6 characters.';
                }
                return null;
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: (){}, child: Text('Forgot Password?', style: TextStyle(fontSize: 15, color: Colors.blue),))
              ],
            ),
            if (error_mess.isNotEmpty)
              Padding(padding: EdgeInsets.only(bottom: 10),
              child: Text(error_mess, style: TextStyle(color: Colors.red),),),
            SizedBox(height: 30,),
            ElevatedButton.icon(onPressed: isLoading ? null : () {
              if (_formKey.currentState!.validate()){
                _login();
              }
            }, icon: Icon(Icons.login),
            label: Text('Login'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white
            ), 
            )
          ],
        )),
    );
  }
}