import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/core/utils/app_toast.dart';
import 'package:test1/services/auth_services.dart';
import 'package:test1/widgets/custom_password_field.dart';
import 'package:test1/widgets/custom_text_field.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {

  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final AuthServices _authServices = AuthServices();
  bool isLoading = false;
  GlobalKey<FormState> formKey = GlobalKey();
  static final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  
    String? email ;
    String? password ;

  @override
  Widget build(BuildContext context) {
    Widget emailTextField = _buildEmailTextField();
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
                    Text("Personal Manager" , style: TextStyle(color: context.colors.primary),),
                    emptySpace,
                    emptySpace,
                    Text("Welcome back" , style: context.textStyles.headlineMedium,),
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
                            emailTextField,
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

  _buildEmailTextField() {
    return CustomTextField(
      hintText: "you@example.com",
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Email is required";
        }
        final cleanEmail = value.trim();
        if (!emailRegex.hasMatch(cleanEmail)) {
          return "Enter a correct email";
        }
        return null;
      },
onSaved: (userEmail){
        email = userEmail?.trim();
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
        return null;
      },
      onSaved: (userPassword){
        password = userPassword;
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
        onPressed: isLoading ? null : _login,
        child: isLoading ? SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: context.colors.onPrimary,
            strokeWidth: 2.5,
          ),
        ): Text(
          "Log in",
          style: TextStyle(color: context.colors.onPrimary, fontSize: 16),
        ),
        color: context.colors.primary,
        disabledColor: context.colors.primary,
      ),
    );
  }


  Future<void> _login() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    formKey.currentState!.save();
    setState(() {
      isLoading = true;
    });

    try {
      await _authServices.login(email: email!, password: password!);
      if (!mounted) return;
      AppToast.showSuccess(
        context: context,
        message: "Logged in successfully",
      );
      ref.read(authProvider.notifier).setAuthenticated();
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');

      AppToast.showError(context: context, message: message);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  _buildGoToRegisterPage() {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text("Don't have an account?", style: TextStyle(fontSize: 15)),
        GestureDetector(
          onTap: isLoading ? null : () {
            context.pushReplacement('/register');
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
