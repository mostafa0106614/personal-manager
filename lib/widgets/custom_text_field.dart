import 'package:flutter/material.dart';
class CustomTextField extends StatelessWidget {

  final String hintText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final TextCapitalization capitalization ;
  final  String? initialTaskValue;

  const CustomTextField({super.key,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    required this.validator,
    this.onSaved,
    this.capitalization = TextCapitalization.none,
    this.initialTaskValue
  });
@override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialTaskValue,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        hintText: hintText,
      ),
      keyboardType: keyboardType,
        validator: validator,
      onSaved: onSaved,
    );
  }

}