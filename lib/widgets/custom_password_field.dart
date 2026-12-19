import 'package:flutter/material.dart';
import 'package:test1/theme/theme_extensions.dart';

class CustomPasswordField extends StatefulWidget {
  final String hintText;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final void Function(String?)? onChange;
  final Widget? icon;

  const CustomPasswordField({
    super.key,
    required this.hintText,
    required this.validator,
    this.onSaved,
    this.onChange,
    this.icon
  });

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool isObscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: isObscure,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
          borderRadius: BorderRadius.circular(8)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: context.colors.primary , width: 2)
        ),
        hintText: widget.hintText,
        suffixIcon: IconButton(
          icon: Icon(isObscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () {
            setState(() {
              isObscure = !isObscure;
            });
          },
        ),
        prefixIcon: widget.icon,
      // Dynamically change the prefix icon color based on the TextFormField state (Purple when focused, grey otherwise.).
        prefixIconColor: WidgetStateColor.resolveWith((states){
          if (states.contains(WidgetState.focused)){
            return context.colors.primary;}
          return Colors.grey;
      })
      ),
      keyboardType: TextInputType.visiblePassword,
      validator: widget.validator,
      onSaved: widget.onSaved,
      onChanged: widget.onChange,
    );
  }
}
