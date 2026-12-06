import 'package:flutter/material.dart';
import 'package:test1/authentication/login_page.dart';
import 'package:test1/data/user_data.dart';
import 'package:test1/widgets/custom_password_field.dart';
import 'package:test1/widgets/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  GlobalKey<FormState> formKey = GlobalKey();
  String selectedGender = "male";
  String? username;

  String? email;

  String? age;

  String? password;

  static final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  @override
  Widget build(BuildContext context) {
    Widget usernameTextField = _buildUsernameTextField();
    Widget emailTextField = _buildEmailTextField();
    Widget passwordTextField = _buildPasswordTextField();
    Widget confirmPasswordTextField = _buildConfirmPasswordTextField();
    Widget ageTextField = _buildAgeTextField();
    Widget gender = _buildMaleFemaleRadio();
    Widget termsAndConditionsBox = _buildCheckBox();
    Widget registerButton = _buildRegisterButton();
    Widget emptySpace = SizedBox(height: 10);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Registration page",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue,
      ),

      body: Container(
        padding: EdgeInsets.all(12),
        child: Form(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                emptySpace,
                usernameTextField,
                emptySpace,
                emailTextField,
                emptySpace,
                passwordTextField,
                emptySpace,
                confirmPasswordTextField,
                emptySpace,
                ageTextField,
                emptySpace,
                gender,
                emptySpace,
                termsAndConditionsBox,
                emptySpace,
                _buildGoToLoginPage(),
                emptySpace,
                registerButton,
              ],
            ),
          ),
        ),
      ),
    );
  }

  _buildUsernameTextField() {
    return CustomTextField(
      hintText: "username",
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Username is required";
        }
        return null;
      },
      onSaved: (inputUsername) {
        username = inputUsername?.trim();
      },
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
      },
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
    );
  }

  _buildAgeTextField() {
    return CustomTextField(
      hintText: "age",
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Age is required";
        }
        int? parsedAged = int.tryParse(value);

        if (parsedAged == null) {
          return "Age must be a number";
        }
        if (parsedAged < 10 || parsedAged > 100) {
          return "Enter a valid age (10:100)";
        }

        return null;
      },
      onSaved: (inputAge) {
        age = inputAge;
      },
    );
  }

  _buildMaleFemaleRadio() {
    return RadioGroup<String>(
      groupValue: selectedGender,
      onChanged: (gender) {
        setState(() {
          selectedGender = gender!;
        });
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: RadioListTile(title: Text("Male"), value: "male"),
          ),
          Expanded(
            child: RadioListTile(title: Text("Female"), value: "female"),
          ),
        ],
      ),
    );
  }

  _buildCheckBox() {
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
                title: Text("I agree to the Terms and Conditions"),
                controlAffinity: ListTileControlAffinity.leading,
                value: field.value,
                onChanged: (check) {
                  field.didChange(check);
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
    return MaterialButton(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        if (formKey.currentState!.validate()) {
          formKey.currentState!.save();
          UserData.username = username;
          UserData.email = email;
          UserData.password = password;
          UserData.age = age;
          UserData.selectedGender = selectedGender;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => LoginPage(isRegistered: true,)),
          );
          print("Valid");
        } else {
          print("Not Valid");
        }
      },
      child: Text("Register" , style: TextStyle(color: Colors.white),),
      color: Colors.blue,
    );
  }

  _buildGoToLoginPage() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Have an account?"),
        GestureDetector(
          onTap: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => LoginPage()),
            );
          },
          child: Text(
            "Login",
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
