import 'package:flutter/material.dart';
import 'package:test1/theme/theme_extensions.dart';

class CustomPasswordField extends StatefulWidget {
  final String hintText;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final void Function(String?)? onChange;
  final Widget? icon;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final AutovalidateMode validateMode ;
  const CustomPasswordField({
    super.key,
    required this.hintText,
    required this.validator,
    this.onSaved,
    this.onChange,
    this.icon,
    this.fieldKey,
    this.validateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool isObscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: widget.fieldKey,
      obscureText: isObscure,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderSide: BorderSide(color: context.colors.outline, width: 1),
          borderRadius: BorderRadius.circular(8)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: context.colors.primary , width: 2)
        ),
        hintText: widget.hintText,
        suffixIcon: IconButton(
          icon: Icon(isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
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
          return context.colors.onSurfaceVariant;
      })
      ),
      keyboardType: TextInputType.visiblePassword,
      validator: widget.validator,
      onSaved: widget.onSaved,
      onChanged: widget.onChange,
      autovalidateMode: widget.validateMode,
    );
  }
}
