import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/core/utils/app_toast.dart';
import 'package:test1/data/user_data.dart';
import 'package:test1/theme/theme_extensions.dart';
import 'package:test1/widgets/custom_password_field.dart';
import 'package:test1/widgets/custom_text_field.dart';
import 'package:test1/services/auth_services.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  final AuthServices _authServices = AuthServices();
  bool isLoading = false;
  GlobalKey<FormState> formKey = GlobalKey();
  final confirmPasswordKey = GlobalKey<FormFieldState>();
  String selectedGender = "male";
  String? userFullName;

  String? email;

  String? age;

  String? password;

  static final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  Widget build(BuildContext context) {
    Widget fullNameTextField = _buildFullNameTextField();
    Widget emailTextField = _buildEmailTextField();
    Widget passwordTextField = _buildPasswordTextField();
    Widget confirmPasswordTextField = _buildConfirmPasswordTextField();
    Widget termsAndConditionsBox = _buildtermsAndConditionsCheckBox();
    Widget registerButton = _buildRegisterButton();
    Widget emptySpace = SizedBox(height: 10);
    return Scaffold(
      body: Form(
        autovalidateMode: AutovalidateMode.disabled,
        key: formKey,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Column(
                    children: [
                      Image.asset(
                        'assets/icon/app_logo.png',
                        width: 65,
                        height: 65,
                      ),
                      Text(
                        "Personal Manger",
                        style: TextStyle(color: context.colors.primary),
                      ),
                      emptySpace,
                      emptySpace,
                      Text(
                        "Create your account",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      emptySpace,
                      Text(
                        "A calmer way to plan your day",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                  emptySpace,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      emptySpace,
                      Text("Full Name"),
                      fullNameTextField,
                      emptySpace,
                      Text("Email address"),
                      emailTextField,
                      emptySpace,
                      Text("Password"),
                      passwordTextField,
                      emptySpace,
                      Text("Confirm Password"),
                      confirmPasswordTextField,
                      emptySpace,
                      termsAndConditionsBox,
                      emptySpace,
                      _buildGoToLoginPage(),
                      emptySpace,
                    ],
                  ),
                  registerButton,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _buildFullNameTextField() {
    return CustomTextField(
      hintText: "Mostafa Saad",
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Full Name is required";
        }
        return null;
      },
      onSaved: (inputFullName) {
        userFullName = inputFullName?.trim();
      },
      icon: Icon(Icons.person),
    );
  }

  _buildEmailTextField() {
    return CustomTextField(
      hintText: "Email",
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Email is required";
        }
        final cleanEmail = value.trim();

        if (!emailRegex.hasMatch(cleanEmail)) {
          return "Enter a valid email";
        }

        return null;
      },
      onSaved: (inputEmail) {
        email = inputEmail?.trim();
      },
      icon: Icon(Icons.email_outlined),
    );
  }

  _buildPasswordTextField() {
    return CustomPasswordField(
      hintText: "password",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Password is required";
        }
        if (value.length < 8) {
          return "Password must be at least 8 characters";
        }
        return null;
      },
      onSaved: (inputPassword) {
        password = inputPassword;
      },
      onChange: (value) {
        password = value;
        if (confirmPasswordKey.currentState?.hasInteractedByUser == true) {
          confirmPasswordKey.currentState?.validate();
        }
      },
      icon: Icon(Icons.lock_outline),
    );
  }

  _buildConfirmPasswordTextField() {
    return CustomPasswordField(
      hintText: "confirm password",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please confirm your password";
        }
        if (value != password) {
          return "Passwords do not match";
        }
        return null;
      },
      fieldKey: confirmPasswordKey,
      icon: Icon(Icons.lock_outline),
    );
  }

  _buildtermsAndConditionsCheckBox() {
    return FormField(
      initialValue: false,
      validator: (value) {
        if (value == false) {
          return "You must agree to the Terms and Conditions";
        }
        return null;
      },
      builder: (field) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: field.hasError ? Colors.red : Colors.white,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              CheckboxListTile(
                title: Text(
                  "I agree to the Terms and Conditions",
                  style: TextStyle(fontSize: 14),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                value: field.value,
                onChanged: (check) {
                  field.didChange(check);
                  field.validate();
                },
              ),
              if (field.hasError)
                Text(field.errorText!, style: TextStyle(color: Colors.red)),
            ],
          ),
        );
      },
    );
  }

  _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: MaterialButton(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        onPressed: isLoading ? null : _register,
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                "Register",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
        color: context.colors.primary,
        disabledColor: context.colors.primary,
      ),
    );
  }

  Future<void> _register() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    formKey.currentState!.save();
    setState(() {
      isLoading = true;
    });

    try {
      await _authServices.register(
        name: userFullName!,
        email: email!,
        password: password!,
      );
      AppToast.showSuccess(
        context: context,
        message: "Account created successfully",
      );
      context.pushReplacement('/login');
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

  _buildGoToLoginPage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Have an account? ", style: TextStyle(fontSize: 16)),
        GestureDetector(
          onTap: isLoading
              ? null
              : () {
                  context.pushReplacement('/login');
                },
          child: Text(
            "Log in",
            style: TextStyle(
              fontSize: 16,
              color: context.colors.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
