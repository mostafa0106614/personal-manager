import 'package:flutter/material.dart';
import 'package:test1/theme/theme_extensions.dart';
class CustomTextField extends StatelessWidget {

  final String hintText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final TextCapitalization capitalization ;
  final  String? initialTaskValue;
  final Widget? icon;
  const CustomTextField({super.key,
    required this.hintText,
    this.keyboardType = TextInputType.text,
    required this.validator,
    this.onSaved,
    this.capitalization = TextCapitalization.none,
    this.initialTaskValue,
    this.icon
  });
@override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialTaskValue,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400 ,width: 1)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: context.colors.primary , width: 2)
        ),
        hintText: hintText,
        prefixIcon: icon,
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return context.colors.primary;
          }
          return Colors.grey;
        }),
      ),
      keyboardType: keyboardType,
        validator: validator,
      onSaved: onSaved,

    );
  }

}