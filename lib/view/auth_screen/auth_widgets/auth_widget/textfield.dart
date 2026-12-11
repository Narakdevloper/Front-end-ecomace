
import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

class ThemedTextField extends StatelessWidget {
  const ThemedTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AuthTheme.label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          style: AuthTheme.body,
          cursorColor: AuthTheme.accent,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 17, color: AuthTheme.accent),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AuthTheme.fieldFill,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
