import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/authentication/register_page.dart';
import 'package:test1/data/user_data.dart';
import 'package:test1/widgets/custom_password_field.dart';
import 'package:test1/widgets/custom_text_field.dart';
import 'package:test1/theme/theme_extensions.dart';

class LoginPage extends StatefulWidget {
  final bool isRegistered;

  const LoginPage({super.key, this.isRegistered = false});

  @override
  State<LoginPage> createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  GlobalKey<FormState> formKey = GlobalKey();
  static final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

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
    Widget emptySpace = SizedBox(height: 8);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                Column(
                  children: [
                    Image.asset('assets/icon/app_logo.png', width: 65, height: 65),
                    Text("Personal Manger" , style: TextStyle(color: context.colors.primary),),
                    emptySpace,
                    emptySpace,
                    Text("Welcome back" , style: TextStyle(fontSize: 30 , fontWeight: FontWeight.w500),),
                    emptySpace,
                    Text("Sign in to continue" ,style: TextStyle(fontSize: 15),),
                  ],
                ),
                Center(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    child: Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            emptySpace,
                            Text("Email address", textAlign: TextAlign.start),
                            emptySpace,
                            usernameOrEmailTextField,
                            SizedBox(height: 20),
                            Text("Password", textAlign: TextAlign.start),
                            emptySpace,
                            passwordTextField,
                            SizedBox(height: 20),
                            loginButton,
                            SizedBox(height: 20),
                            _buildGoToRegisterPage(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _buildUsernameOrEmailTextField() {
    return CustomTextField(
      hintText: "you@example.com",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Email is required";
        }
        final cleanEmail = value.trim();
        if (!emailRegex.hasMatch(cleanEmail)) {
          return "Enter a correct email";
        }
        if (value.trim() != UserData.email) {
          return "Email is not exist";
        }
        return null;
      },
      icon: Icon(Icons.email_outlined),
      validateMode: AutovalidateMode.disabled,
    );

  }

  _buildPasswordTextField() {
    return CustomPasswordField(
      hintText: "••••••••",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Password is required";
        }
        if (value != UserData.password) {
          return "incorrect password";
        }
        return null;
      },
      icon: Icon(Icons.lock_outline),
      validateMode: AutovalidateMode.disabled,
    );
  }

  _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: MaterialButton(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        onPressed: () {
          if (formKey.currentState!.validate()) {
            context.go('/home');
            print("Valid");
          } else {
            print("Not Valid");
          }
        },
        child: Text(
          "Log in",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        color: context.colors.primary,
      ),
    );
  }

  _buildGoToRegisterPage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Don't have an account?", style: TextStyle(fontSize: 15)),
        GestureDetector(
          onTap: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => RegisterPage()),
            );
          },
          child: Text(
            " Sign up",
            style: TextStyle(
              color: context.colors.primary,
              decoration: TextDecoration.underline,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
