import 'package:flutter/material.dart';
import 'package:test1/authentication/register_page.dart';
import 'package:test1/home//home_page.dart';
import 'package:test1/data/user_data.dart';
import 'package:test1/widgets/custom_password_field.dart';
import 'package:test1/widgets/custom_text_field.dart';

class LoginPage extends StatefulWidget {
  final bool isRegistered;

  const LoginPage({super.key, this.isRegistered = false});

  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  GlobalKey<FormState> formKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isRegistered) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Register Success")));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget usernameOrEmailTextField = _buildUsernameOrEmailTextField();
    Widget passwordTextField = _buildPasswordTextField();
    Widget loginButton = _buildLoginButton();
    Widget emptySpace = SizedBox(height: 10);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Login page",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
      ),

      body: Container(
        padding: EdgeInsets.all(12),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                emptySpace,
                usernameOrEmailTextField,
                emptySpace,
                passwordTextField,
                emptySpace,
                _buildGoToRegisterPage(),
                emptySpace,
                loginButton,
              ],
            ),
          ),
        ),
      ),
    );
  }

  _buildUsernameOrEmailTextField() {
    return CustomTextField(
      hintText: "username or email",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Username is required";
        }
        if (value.trim() != UserData.username &&
            value.trim() != UserData.email) {
          return "Username or Email is not correct";
        }
        return null;
      },
    );
  }

  _buildPasswordTextField() {
    return CustomPasswordField(
      hintText: "password",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Password is required";
        }
        if (value != UserData.password) {
          return "incorrect password";
        }
        return null;
      },
    );
  }

  _buildLoginButton() {
    return MaterialButton(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        if (formKey.currentState!.validate()) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
          print("Valid");
        } else {
          print("Not Valid");
        }
      },
      child: Text("Login" , style: TextStyle(color: Colors.white),),
      color: Colors.blue,
    );
  }

  _buildGoToRegisterPage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Don't have an account?"),
        GestureDetector(
          onTap: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => RegisterPage()),
            );
          },
          child: Text(
            "Register now",
            style: TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
